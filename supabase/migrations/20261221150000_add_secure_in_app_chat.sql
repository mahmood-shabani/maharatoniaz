create schema if not exists private;
create or replace function private.is_phone_verified_chat_user()
returns boolean language sql stable security definer set search_path = ''
as $$ select exists (select 1 from auth.users u where u.id = (select auth.uid()) and u.phone_confirmed_at is not null and nullif(u.phone, '') is not null); $$;
revoke all on function private.is_phone_verified_chat_user() from public, anon;
grant execute on function private.is_phone_verified_chat_user() to authenticated;
create table if not exists public.conversations (
 id uuid primary key default gen_random_uuid(),
 customer_id uuid not null references auth.users(id) on delete cascade,
 worker_id uuid not null references auth.users(id) on delete cascade,
 created_at timestamptz not null default now(),
 last_message_at timestamptz,
 last_message_preview text,
 constraint conversations_distinct_participants check (customer_id <> worker_id),
 constraint conversations_unique_pair unique (customer_id, worker_id)
);
create index if not exists conversations_customer_last_message_idx on public.conversations (customer_id, last_message_at desc nulls last);
create index if not exists conversations_worker_last_message_idx on public.conversations (worker_id, last_message_at desc nulls last);
create table if not exists public.messages (
 id uuid primary key default gen_random_uuid(),
 conversation_id uuid not null references public.conversations(id) on delete cascade,
 sender_id uuid not null references auth.users(id) on delete cascade,
 content text not null,
 created_at timestamptz not null default now(),
 read_at timestamptz,
 constraint messages_content_length check (char_length(btrim(content)) between 1 and 4000)
);
create index if not exists messages_conversation_created_idx on public.messages (conversation_id, created_at);
alter table public.conversations enable row level security;
alter table public.messages enable row level security;
revoke all on public.conversations, public.messages from anon, authenticated;
grant select, insert on public.conversations to authenticated;
grant select, insert on public.messages to authenticated;
grant update (read_at) on public.messages to authenticated;
create policy "chat participants can read conversations" on public.conversations for select to authenticated using ((select auth.uid()) in (customer_id, worker_id));
create policy "verified customers can start worker conversations" on public.conversations for insert to authenticated with check (
 customer_id = (select auth.uid()) and private.is_phone_verified_chat_user()
 and exists (select 1 from public.worker_profiles wp where wp.user_id = worker_id and wp.is_available = true and wp.admin_disabled_at is null)
);
create policy "chat participants can read messages" on public.messages for select to authenticated using (
 exists (select 1 from public.conversations c where c.id = conversation_id and (select auth.uid()) in (c.customer_id, c.worker_id))
);
create policy "verified participants can send messages" on public.messages for insert to authenticated with check (
 sender_id = (select auth.uid()) and private.is_phone_verified_chat_user()
 and exists (select 1 from public.conversations c where c.id = conversation_id and (select auth.uid()) in (c.customer_id, c.worker_id))
);
create policy "recipients can mark messages as read" on public.messages for update to authenticated using (
 sender_id <> (select auth.uid()) and exists (select 1 from public.conversations c where c.id = conversation_id and (select auth.uid()) in (c.customer_id, c.worker_id))
) with check (
 sender_id <> (select auth.uid()) and read_at is not null and exists (select 1 from public.conversations c where c.id = conversation_id and (select auth.uid()) in (c.customer_id, c.worker_id))
);
create or replace function private.refresh_conversation_last_message()
returns trigger language plpgsql security definer set search_path = ''
as $$ begin update public.conversations set last_message_at = new.created_at, last_message_preview = left(new.content, 160) where id = new.conversation_id; return new; end; $$;
revoke all on function private.refresh_conversation_last_message() from public, anon, authenticated;
create trigger refresh_conversation_last_message after insert on public.messages for each row execute function private.refresh_conversation_last_message();
do $$ begin
 if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'messages') then
  alter publication supabase_realtime add table public.messages;
 end if;
end $$;
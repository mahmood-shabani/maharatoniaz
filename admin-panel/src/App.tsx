import { FormEvent, useEffect, useState } from 'react';
import { Activity, BadgeCheck, BriefcaseBusiness, FolderKanban, LayoutDashboard, LogOut, Mail, ShieldCheck, Users, Wrench, Search, ChevronRight, ChevronLeft, MapPin, Phone, CalendarDays, UserRound, Images, RefreshCw, FileImage, ClipboardCheck, UserCog, ScrollText, CheckCircle2, XCircle, UserPlus, MessageSquareWarning, Star, Flag, Package } from 'lucide-react';
import { hasSupabaseConfig, supabase } from './lib/supabase';

type SessionState = 'loading' | 'signedOut' | 'recovery' | 'notAdmin' | 'ready' | 'configError';
type AdminInfo = { role: string; email: string; permissions: string[] };
type DashboardStats = { users: number; workers: number; projects: number; pending_verifications: number; categories: number };
type ManagedUser = { id: string; display_name: string | null; phone: string | null; is_worker: boolean; worker_available: boolean; has_worker_profile: boolean; admin_disabled_at: string | null; admin_status_reason: string | null; city: string | null; province: string | null; created_at: string };
type UsersPage = { total: number; items: ManagedUser[]; limit: number; offset: number };
type ManagedMedia = { id: string; object_name: string; bucket_id: string; created_at: string; mime_type: string | null; file_size: string | null; owner_id: string | null; owner_name: string | null; owner_phone: string | null; media_title: string };
type MediaPage = { total: number; items: ManagedMedia[]; limit: number; offset: number };
type ManagedCategory = { id: string; name: string; parent_id: string | null; parent_name: string | null; is_active: boolean };
type CategoryPage = { total: number; items: ManagedCategory[] };
type ManagedProject = { id: string; title: string; description: string; status: string; created_at: string; budget_min: number | null; budget_max: number | null; customer_name: string | null; customer_phone: string | null; city: string | null; province: string | null; category_name: string | null };
type ProjectsPage = { total: number; items: ManagedProject[]; limit: number; offset: number };
type VerificationItem = { id:string; worker_profile_id:string; user_id:string; worker_name:string|null; phone:string|null; profession:string|null; verification_type:'identity'|'documents'|'field'; status:'pending'|'approved'|'rejected'; created_at:string; verified_at:string|null; notes:string|null; identity_verified:boolean; documents_verified:boolean; field_verified:boolean };
type ActivityItem = { id:number; actor_user_id:string|null; actor_email:string|null; action:string; target_type:string|null; target_id:string|null; details:Record<string,unknown>; created_at:string };
type WorkerReport = { id:string; reason:string; details:string; status:string; admin_note:string|null; created_at:string; worker_name:string|null; worker_phone:string|null; reporter_name:string|null; reporter_phone:string|null };
type WorkerReview = { id:string; rating:number; comment:string|null; created_at:string; is_visible:boolean; moderation_reason:string|null; worker_name:string|null; worker_phone:string|null; customer_name:string|null };
type AppRelease = { id:string; version:string; build_number:number; release_notes:string; object_path:string; file_size:number; is_current:boolean; published_at:string };
type AdminMember = { user_id:string; email:string|null; is_active:boolean; role_key:string; role_name:string; created_at:string; overrides:Record<string,boolean>; permissions:Record<string,boolean> };

export default function App() {
  const [state, setState] = useState<SessionState>(hasSupabaseConfig ? 'loading' : 'configError');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [newPassword, setNewPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const [admin, setAdmin] = useState<AdminInfo | null>(null);
  const [activeSection, setActiveSection] = useState('داشبورد');
  const [forgotPassword, setForgotPassword] = useState(false);
  const [resetNotice, setResetNotice] = useState(false);
  const [magicLinkNotice, setMagicLinkNotice] = useState(false);
  const [stats, setStats] = useState<DashboardStats | null>(null);
  const [statsLoading, setStatsLoading] = useState(false);
  const [statsError, setStatsError] = useState('');
  const [usersPage, setUsersPage] = useState<UsersPage | null>(null);
  const [usersLoading, setUsersLoading] = useState(false);
  const [usersError, setUsersError] = useState('');
  const [userSearch, setUserSearch] = useState('');
  const [appliedUserSearch, setAppliedUserSearch] = useState('');
  const [userType, setUserType] = useState<'all' | 'user' | 'worker'>('all');
  const [userOffset, setUserOffset] = useState(0);
  const [selectedUser, setSelectedUser] = useState<ManagedUser | null>(null);
  const [mediaPage, setMediaPage] = useState<MediaPage | null>(null);
  const [mediaLoading, setMediaLoading] = useState(false);
  const [mediaError, setMediaError] = useState('');
  const [mediaSearch, setMediaSearch] = useState('');
  const [appliedMediaSearch, setAppliedMediaSearch] = useState('');
  const [mediaReload, setMediaReload] = useState(0);
  const [selectedMediaBucket, setSelectedMediaBucket] = useState('profile-photos');
  const [mediaSignedUrls, setMediaSignedUrls] = useState<Record<string, string>>({});
  const [categoriesPage, setCategoriesPage] = useState<CategoryPage | null>(null);
  const [categoriesLoading, setCategoriesLoading] = useState(false);
  const [categoriesError, setCategoriesError] = useState('');
  const [categorySearch, setCategorySearch] = useState('');
  const [appliedCategorySearch, setAppliedCategorySearch] = useState('');
  const [categoryName, setCategoryName] = useState('');
  const [categoryParentId, setCategoryParentId] = useState('');
  const [editingCategoryId, setEditingCategoryId] = useState<string | null>(null);
  const [categoryActive, setCategoryActive] = useState(true);
  const [categoryReload, setCategoryReload] = useState(0);
  const [projectsPage, setProjectsPage] = useState<ProjectsPage | null>(null);
  const [projectsLoading, setProjectsLoading] = useState(false);
  const [projectsError, setProjectsError] = useState('');
  const [projectSearch, setProjectSearch] = useState('');
  const [appliedProjectSearch, setAppliedProjectSearch] = useState('');
  const [projectStatus, setProjectStatus] = useState('all');
  const [projectOffset, setProjectOffset] = useState(0);
  const [projectReload, setProjectReload] = useState(0);
  const [verificationItems,setVerificationItems]=useState<VerificationItem[]>([]);
  const [verificationLoading,setVerificationLoading]=useState(false);
  const [verificationError,setVerificationError]=useState('');
  const [verificationStatus,setVerificationStatus]=useState('pending');
  const [verificationType,setVerificationType]=useState('all');
  const [verificationSearch,setVerificationSearch]=useState('');
  const [verificationNote,setVerificationNote]=useState<Record<string,string>>({});
  const [verificationReload,setVerificationReload]=useState(0);
  const [feedbackReports,setFeedbackReports]=useState<WorkerReport[]>([]);
  const [feedbackReviews,setFeedbackReviews]=useState<WorkerReview[]>([]);
  const [feedbackLoading,setFeedbackLoading]=useState(false);
  const [feedbackError,setFeedbackError]=useState('');
  const [feedbackSearch,setFeedbackSearch]=useState('');
  const [feedbackStatus,setFeedbackStatus]=useState('pending');
  const [feedbackReload,setFeedbackReload]=useState(0);
  const [releaseVersion,setReleaseVersion]=useState('');
  const [releaseBuild,setReleaseBuild]=useState('');
  const [releaseNotes,setReleaseNotes]=useState('');
  const [releaseFile,setReleaseFile]=useState<File|null>(null);
  const [releaseHistory,setReleaseHistory]=useState<AppRelease[]>([]);
  const [releaseLoading,setReleaseLoading]=useState(false);
  const [releaseError,setReleaseError]=useState('');
  const [releaseSuccess,setReleaseSuccess]=useState('');
  const [releaseReload,setReleaseReload]=useState(0);
  const [activityItems,setActivityItems]=useState<ActivityItem[]>([]);
  const [activityTotal,setActivityTotal]=useState(0);
  const [activityLoading,setActivityLoading]=useState(false);
  const [activityError,setActivityError]=useState('');
  const [activityOffset,setActivityOffset]=useState(0);
  const [admins,setAdmins]=useState<AdminMember[]>([]);
  const [adminsLoading,setAdminsLoading]=useState(false);
  const [adminsError,setAdminsError]=useState('');
  const [adminsReload,setAdminsReload]=useState(0);
  const [inviteEmail,setInviteEmail]=useState('');
  const [inviteRole,setInviteRole]=useState('support_operator');
  const [invitePermissions,setInvitePermissions]=useState<Record<string,boolean>>({'dashboard.view':true});
  const [selectedAdmin,setSelectedAdmin]=useState<AdminMember|null>(null);
  const [adminRole,setAdminRole]=useState('support_operator');
  const [adminActive,setAdminActive]=useState(true);
  const [adminPermissions,setAdminPermissions]=useState<Record<string,boolean>>({});

  useEffect(() => {
    if (!supabase) return;
    let alive = true;
    const hashParams = new URLSearchParams(window.location.hash.replace(/^#/, ''));
    const queryParams = new URLSearchParams(window.location.search);
    let recoveryFlow = hashParams.get('type') === 'recovery' || queryParams.get('type') === 'recovery';
    if (recoveryFlow) setState('recovery');
    const { data: listener } = supabase.auth.onAuthStateChange((event, session) => {
      if (!alive) return;
      if (event === 'PASSWORD_RECOVERY') { recoveryFlow = true; setState('recovery'); return; }
      if (recoveryFlow) return;
      if (!session) { setAdmin(null); setState('signedOut'); }
      else if (event !== 'INITIAL_SESSION') void verifyAdmin(session.user.id, session.user.email ?? '');
    });
    const check = async () => {
      const { data: { session } } = await supabase!.auth.getSession();
      if (!alive || recoveryFlow) return;
      if (!session) { setState('signedOut'); return; }
      await verifyAdmin(session.user.id, session.user.email ?? '');
    };
    void check();
    return () => { alive = false; listener.subscription.unsubscribe(); };
  }, []);

  useEffect(() => {
    if (state !== 'ready' || activeSection !== 'داشبورد' || !supabase) return;
    let alive = true;
    setStatsLoading(true); setStatsError('');
    supabase.rpc('admin_dashboard_stats').then(({ data, error: statsLoadError }) => {
      if (!alive) return;
      if (statsLoadError) { setStatsError('دریافت آمار انجام نشد. مجوز داشبورد و اتصال پایگاه داده را بررسی کن.'); setStats(null); }
      else setStats(data as DashboardStats);
      setStatsLoading(false);
    });
    return () => { alive = false; };
  }, [state, activeSection]);

  useEffect(() => {
    if (state !== 'ready' || !['کاربران', 'استادکاران'].includes(activeSection) || !supabase) return;
    let alive = true;
    setUsersLoading(true); setUsersError('');
    supabase.rpc('admin_list_users', {
      p_search: appliedUserSearch || null,
      p_user_type: activeSection === 'استادکاران' ? 'worker' : userType,
      p_limit: 20,
      p_offset: userOffset,
    }).then(({ data, error: loadError }) => {
      if (!alive) return;
      if (loadError) {
        setUsersError(loadError.code === '42501'
          ? 'حساب شما مجوز مشاهده کاربران را ندارد.'
          : 'دریافت فهرست کاربران انجام نشد. اتصال و مجوز دسترسی را بررسی کن.');
        setUsersPage(null);
      } else {
        setUsersPage(data as UsersPage);
      }
      setUsersLoading(false);
    });
    return () => { alive = false; };
  }, [state, activeSection, appliedUserSearch, userType, userOffset]);

  useEffect(() => {
    if (state !== 'ready' || activeSection !== 'رسانه‌ها') return;
    const client = supabase;
    if (!client) return;
    let alive = true;
    setMediaLoading(true); setMediaError('');
    (async () => {
      const { data, error: loadError } = await client.rpc('admin_list_media', {
        p_bucket: selectedMediaBucket, p_search: appliedMediaSearch || null, p_limit: 40, p_offset: 0
      });
      if (!alive) return;
      if (loadError) {
        setMediaError(loadError.code === '42501' ? 'حساب شما مجوز مشاهده رسانه‌ها را ندارد.' : 'دریافت تصاویر انجام نشد. اتصال و مجوز دسترسی را بررسی کن.');
        setMediaPage(null); setMediaSignedUrls({});
      } else {
        const page = data as MediaPage;
        const signed = await Promise.all(page.items.map(async item => {
          if (item.bucket_id === 'profile-photos') {
            return [item.id, client.storage.from(item.bucket_id).getPublicUrl(item.object_name).data.publicUrl] as const;
          }
          const { data: signedData } = await client.storage.from(item.bucket_id).createSignedUrl(item.object_name, 300);
          return [item.id, signedData?.signedUrl || ''] as const;
        }));
        if (!alive) return;
        setMediaPage(page);
        setMediaSignedUrls(Object.fromEntries(signed));
      }
      setMediaLoading(false);
    })().catch(() => {
      if (alive) { setMediaError('بارگذاری تصاویر با خطا روبه‌رو شد. مجوز دسترسی مخزن را بررسی کن.'); setMediaLoading(false); }
    });
    return () => { alive = false; };
  }, [state, activeSection, appliedMediaSearch, mediaReload, selectedMediaBucket]);

  useEffect(() => {
    if (state !== 'ready' || activeSection !== 'دسته‌بندی‌ها' || !supabase) return;
    let alive = true;
    setCategoriesLoading(true); setCategoriesError('');
    supabase.rpc('admin_list_categories', { p_search: appliedCategorySearch || null }).then(({ data, error: loadError }) => {
      if (!alive) return;
      if (loadError) { setCategoriesError(loadError.code === '42501' ? 'حساب شما مجوز مدیریت دسته‌بندی‌ها را ندارد.' : 'دریافت دسته‌بندی‌ها انجام نشد. اتصال و مجوز دسترسی را بررسی کن.'); setCategoriesPage(null); }
      else setCategoriesPage(data as CategoryPage);
      setCategoriesLoading(false);
    });
    return () => { alive = false; };
  }, [state, activeSection, appliedCategorySearch, categoryReload]);

  useEffect(() => {
    if (state !== 'ready' || activeSection !== 'پروژه‌ها' || !supabase) return;
    let alive = true;
    setProjectsLoading(true); setProjectsError('');
    supabase.rpc('admin_list_projects', {
      p_search: appliedProjectSearch || null, p_status: projectStatus,
      p_limit: 20, p_offset: projectOffset,
    }).then(({ data, error: loadError }) => {
      if (!alive) return;
      if (loadError) { setProjectsError(loadError.code === '42501' ? 'حساب شما مجوز مشاهده پروژه‌ها را ندارد.' : 'دریافت پروژه‌ها انجام نشد. اتصال و مجوز دسترسی را بررسی کن.'); setProjectsPage(null); }
      else setProjectsPage(data as ProjectsPage);
      setProjectsLoading(false);
    });
    return () => { alive = false; };
  }, [state, activeSection, appliedProjectSearch, projectStatus, projectOffset, projectReload]);

  useEffect(() => {
    if(state!=='ready'||activeSection!=='تأیید مدارک'||!supabase)return;
    let alive=true;setVerificationLoading(true);setVerificationError('');
    supabase.rpc('admin_list_verifications',{p_status:verificationStatus,p_type:verificationType,p_search:verificationSearch.trim()||null}).then(({data,error:loadError})=>{
      if(!alive)return;
      if(loadError){setVerificationError(loadError.code==='42501'?'حساب شما مجوز بررسی استادکاران را ندارد.':'دریافت درخواست‌های تأیید انجام نشد.');setVerificationItems([]);}
      else setVerificationItems((data as {items:VerificationItem[]}).items||[]);
      setVerificationLoading(false);
    });
    return()=>{alive=false;};
  },[state,activeSection,verificationStatus,verificationType,verificationSearch,verificationReload]);

  useEffect(() => {
    if(state!=='ready'||activeSection!=='گزارش‌ها و نظرات'||!supabase)return;
    let alive=true;setFeedbackLoading(true);setFeedbackError('');
    Promise.all([
      supabase.rpc('admin_list_worker_reports',{p_status:feedbackStatus,p_search:feedbackSearch.trim()||null,p_limit:50,p_offset:0}),
      supabase.rpc('admin_list_worker_reviews',{p_search:feedbackSearch.trim()||null,p_limit:50,p_offset:0}),
    ]).then(([reportsResult,reviewsResult])=>{
      if(!alive)return;
      if(reportsResult.error||reviewsResult.error){
        setFeedbackError((reportsResult.error?.code==='42501'||reviewsResult.error?.code==='42501')
          ?'حساب شما مجوز مدیریت نظرها و گزارش‌ها را ندارد.'
          :'دریافت نظرها یا گزارش‌ها انجام نشد. اتصال و مجوز دسترسی را بررسی کن.');
      } else {
        setFeedbackReports((reportsResult.data as {items:WorkerReport[]}).items||[]);
        setFeedbackReviews((reviewsResult.data as {items:WorkerReview[]}).items||[]);
      }
      setFeedbackLoading(false);
    }).catch(()=>{if(alive){setFeedbackError('دریافت اطلاعات انجام نشد.');setFeedbackLoading(false);}});
    return()=>{alive=false;};
  },[state,activeSection,feedbackStatus,feedbackSearch,feedbackReload]);

  useEffect(() => {
    if(state!=='ready'||activeSection!=='انتشار نسخه برنامه'||!supabase)return;
    let alive=true;setReleaseLoading(true);setReleaseError('');
    supabase.from('app_releases').select('*').order('published_at',{ascending:false}).limit(30)
      .then(({data,error:loadError})=>{
        if(!alive)return;
        if(loadError){setReleaseError(loadError.code==='42501'?'حساب شما مجوز مدیریت نسخه‌ها را ندارد.':'دریافت تاریخچه نسخه‌ها انجام نشد.');setReleaseHistory([]);}
        else setReleaseHistory((data||[]) as AppRelease[]);
        setReleaseLoading(false);
      });
    return()=>{alive=false;};
  },[state,activeSection,releaseReload]);

  useEffect(() => {
    if(state!=='ready'||activeSection!=='گزارش فعالیت'||!supabase)return;
    let alive=true;setActivityLoading(true);setActivityError('');
    supabase.rpc('admin_list_activity',{p_limit:50,p_offset:activityOffset}).then(({data,error:loadError})=>{
      if(!alive)return;
      if(loadError){setActivityError(loadError.code==='42501'?'حساب شما مجوز مشاهده گزارش‌ها را ندارد.':'دریافت گزارش فعالیت انجام نشد.');setActivityItems([]);}
      else {setActivityItems((data as {items:ActivityItem[]}).items||[]);setActivityTotal((data as {total:number}).total||0);}
      setActivityLoading(false);
    });
    return()=>{alive=false;};
  },[state,activeSection,activityOffset]);

  useEffect(() => {
    if(state!=='ready'||activeSection!=='مدیران'||admin?.role!=='owner'||!supabase)return;
    let alive=true;setAdminsLoading(true);setAdminsError('');
    supabase.rpc('admin_list_admins').then(({data,error:loadError})=>{
      if(!alive)return;
      if(loadError){setAdminsError('دریافت فهرست مدیران انجام نشد.');setAdmins([]);}
      else setAdmins((data as {items:AdminMember[]}).items||[]);
      setAdminsLoading(false);
    });
    return()=>{alive=false;};
  },[state,activeSection,admin?.role,adminsReload]);

  async function setWorkerAdminStatus(user: ManagedUser, action: 'deactivate'|'reactivate'|'downgrade'|'restore_worker') {
    if (!supabase) return;
    if (!admin?.role || (admin.role !== 'owner' && !admin.permissions.includes('users.manage'))) {
      setUsersError('حساب شما مجوز مدیریت وضعیت استادکار را ندارد.'); return;
    }
    const reason = window.prompt('دلیل این تغییر را وارد کن (در گزارش مدیریتی ثبت می‌شود):');
    if (!reason || reason.trim().length < 3) return;
    const labels: Record<string,string> = {
      deactivate:'غیرفعال‌کردن استادکاری', reactivate:'فعال‌سازی دوباره استادکاری',
      downgrade:'تبدیل نقش به کاربر', restore_worker:'بازگرداندن نقش استادکار'
    };
    if (!window.confirm('آیا از انجام «'+labels[action]+'» برای '+(user.display_name||user.phone||'این حساب')+' مطمئنی؟')) return;
    setBusy(true); setUsersError('');
    const { error: actionError } = await supabase.rpc('admin_set_worker_status', {
      p_user_id:user.id, p_action:action, p_reason:reason.trim()
    });
    if (actionError) setUsersError(actionError.code==='42501'
      ? 'مجوز مدیریت کاربران برای این حساب فعال نیست.'
      : 'تغییر وضعیت انجام نشد. وضعیت حساب و اتصال پایگاه داده را بررسی کن.');
    else {
      setSelectedUser(null);
      setUsersPage(null);
      setUserOffset(0);
      setUsersError('');
      // Refresh the current list from the authoritative database.
      const { data, error: reloadError } = await supabase.rpc('admin_list_users', {
        p_search:appliedUserSearch||null,
        p_user_type:activeSection==='استادکاران'?'worker':userType,
        p_limit:20,p_offset:0
      });
      if (reloadError) setUsersError('تغییر ثبت شد، اما تازه‌سازی فهرست انجام نشد.');
      else setUsersPage(data as UsersPage);
    }
    setBusy(false);
  }

  async function deleteManagedMedia(item: ManagedMedia) {
    if (!supabase) return;
    if (admin?.role !== 'owner' && !admin?.permissions.includes('media.manage')) {
      setMediaError('حساب شما مجوز حذف رسانه‌ها را ندارد.'); return;
    }
    const reason = window.prompt('دلیل حذف این فایل را وارد کن؛ این دلیل در گزارش فعالیت مدیران ثبت می‌شود:');
    if (!reason || reason.trim().length < 3) return;
    if (!window.confirm('این فایل برای همیشه از مخزن «'+item.bucket_id+'» حذف شود؟')) return;

    setBusy(true); setMediaError('');
    try {
      const { error: deleteError } = await supabase.storage.from(item.bucket_id).remove([item.object_name]);
      if (deleteError) throw deleteError;

      const { error: auditError } = await supabase.rpc('admin_log_media_deletion', {
        p_bucket: item.bucket_id,
        p_object_name: item.object_name,
        p_reason: reason.trim(),
      });
      setMediaSignedUrls(current => {
        const next = { ...current };
        delete next[item.id];
        return next;
      });
      setMediaReload(value => value + 1);
      if (auditError) {
        setMediaError('فایل حذف شد، اما ثبت گزارش مدیریتی انجام نشد. لطفاً گزارش فعالیت را بررسی کن.');
      }
    } catch (error) {
      setMediaError('حذف فایل انجام نشد. مجوز دسترسی و اتصال مخزن را بررسی کن.');
    } finally {
      setBusy(false);
    }
  }

  async function publishAppRelease(event:FormEvent<HTMLFormElement>){
    event.preventDefault();
    if(!supabase||!releaseFile)return;
    const version=releaseVersion.trim();
    const build=Number(releaseBuild);
    if(!/^\d+\.\d+\.\d+$/.test(version)||!Number.isInteger(build)||build<=0){setReleaseError('شماره نسخه و شماره ساخت را درست وارد کن.');return;}
    if(!releaseFile.name.toLowerCase().endsWith('.apk')||releaseFile.size<=0||releaseFile.size>100*1024*1024){setReleaseError('فقط فایل APK با حجم حداکثر ۱۰۰ مگابایت قابل بارگذاری است.');return;}
    setBusy(true);setReleaseError('');setReleaseSuccess('');
    try{
      const {data:{user},error:userError}=await supabase.auth.getUser();
      if(userError||!user)throw new Error('نشست مدیر معتبر نیست؛ دوباره وارد پنل شو.');
      const objectPath='releases/'+user.id+'/'+version+'-'+build+'-'+Date.now()+'.apk';
      const {error:uploadError}=await supabase.storage.from('app-releases').upload(objectPath,releaseFile,{contentType:'application/vnd.android.package-archive',cacheControl:'3600',upsert:false});
      if(uploadError)throw uploadError;
      const {error:publishError}=await supabase.rpc('admin_publish_app_release',{p_version:version,p_build_number:build,p_release_notes:releaseNotes.trim(),p_object_path:objectPath,p_file_size:releaseFile.size});
      if(publishError){await supabase.storage.from('app-releases').remove([objectPath]);throw publishError;}
      setReleaseSuccess('نسخه '+version+' (ساخت '+build+') با موفقیت منتشر شد و لینک سایت به‌روز شد.');
      setReleaseFile(null);setReleaseVersion('');setReleaseBuild('');setReleaseNotes('');
      const input=document.getElementById('release-apk-file') as HTMLInputElement|null;if(input)input.value='';
      setReleaseReload(v=>v+1);
    }catch(err){
      const message=err instanceof Error?err.message:'خطا در انتشار نسخه';
      setReleaseError(message.includes('42501')?'حساب شما مجوز انتشار نسخه را ندارد.':'بارگذاری یا انتشار نسخه انجام نشد: '+message);
    }finally{setBusy(false);}
  }

  async function updateWorkerReport(item:WorkerReport,status:'reviewing'|'resolved'|'dismissed'){
    if(!supabase)return;
    const note=window.prompt('یادداشت مدیر (اختیاری):',item.admin_note||'');
    if(note===null)return;
    setBusy(true);setFeedbackError('');
    const {error:actionError}=await supabase.rpc('admin_review_worker_report',{p_report_id:item.id,p_status:status,p_admin_note:note});
    if(actionError)setFeedbackError(actionError.code==='42501'?'مجوز رسیدگی به گزارش‌ها فعال نیست.':'ثبت نتیجه رسیدگی انجام نشد.');
    else setFeedbackReload(v=>v+1);
    setBusy(false);
  }

  async function setWorkerReviewVisibility(item:WorkerReview,visible:boolean){
    if(!supabase)return;
    const reason=window.prompt(visible?'دلیل بازگرداندن نظر (اختیاری):':'دلیل پنهان‌کردن نظر:');
    if(reason===null)return;
    if(!visible&&!reason.trim()){setFeedbackError('برای پنهان‌کردن نظر، دلیل را وارد کن.');return;}
    setBusy(true);setFeedbackError('');
    const {error:actionError}=await supabase.rpc('admin_set_review_visibility',{p_review_id:item.id,p_is_visible:visible,p_reason:reason.trim()});
    if(actionError)setFeedbackError(actionError.code==='42501'?'مجوز مدیریت نظرها فعال نیست.':'تغییر وضعیت نظر انجام نشد.');
    else setFeedbackReload(v=>v+1);
    setBusy(false);
  }

  async function reviewVerification(item:VerificationItem,status:'approved'|'rejected'){
    if(!supabase)return;
    setVerificationError('');
    const {error:reviewError}=await supabase.rpc('admin_review_verification',{p_verification_id:item.id,p_status:status,p_notes:verificationNote[item.id]||null});
    if(reviewError)setVerificationError(reviewError.code==='42501'?'مجوز بررسی مدارک برای این حساب فعال نیست.':'ثبت نتیجه بررسی انجام نشد.');
    else {setVerificationNote(v=>({...v,[item.id]:''}));setVerificationReload(v=>v+1);}
  }

  async function removeAdminMember(member:AdminMember){
    if(!supabase||member.role_key==='owner')return;
    if(!window.confirm('دسترسی مدیریتی این حساب حذف شود؟ حساب کاربری او در مهارت و نیاز حذف نخواهد شد.'))return;
    setBusy(true);setAdminsError('');
    const {error:removeError}=await supabase.rpc('admin_remove_member',{p_user_id:member.user_id});
    if(removeError)setAdminsError('حذف دسترسی مدیر انجام نشد.');
    else {setSelectedAdmin(null);setAdminsReload(v=>v+1);}
    setBusy(false);
  }

  async function inviteAdmin(event:FormEvent){
    event.preventDefault();if(!supabase||!inviteEmail.trim())return;
    setBusy(true);setAdminsError('');
    const {data,error:inviteError}=await supabase.functions.invoke('invite_admin',{body:{email:inviteEmail.trim(),role_key:inviteRole,permissions:Object.fromEntries(permissionOptions.map(([key])=>[key,key==='dashboard.view'?true:!!invitePermissions[key]]))}});
    if(inviteError||data?.error){setAdminsError(data?.error||'دعوت مدیر انجام نشد. تنظیمات تابع دعوت و ایمیل Supabase را بررسی کن.');}
    else {setInviteEmail('');setInvitePermissions({'dashboard.view':true});setAdminsReload(v=>v+1);}
    setBusy(false);
  }

  async function saveAdminMember(event:FormEvent){
    event.preventDefault();if(!supabase||!selectedAdmin)return;
    setBusy(true);setAdminsError('');
    const {error:saveError}=await supabase.rpc('admin_update_member',{p_user_id:selectedAdmin.user_id,p_role_key:adminRole,p_is_active:adminActive,p_permissions:adminPermissions});
    if(saveError)setAdminsError(saveError.code==='42501'?'حساب مالک اصلی قابل تغییر نیست یا مجوز کافی وجود ندارد.':'ذخیره تنظیمات مدیر انجام نشد.');
    else {setSelectedAdmin(null);setAdminsReload(v=>v+1);}
    setBusy(false);
  }

  async function saveCategory(event: FormEvent) {
    event.preventDefault();
    if (!supabase || !categoryName.trim()) return;
    setBusy(true); setCategoriesError('');
    const { error: saveError } = await supabase.rpc('admin_save_category', {
      p_id: editingCategoryId, p_name: categoryName.trim(),
      p_parent_id: categoryParentId || null, p_is_active: categoryActive,
    });
    if (saveError) setCategoriesError(saveError.code === '42501' ? 'مجوز مدیریت دسته‌بندی‌ها برای این حساب فعال نیست.' : saveError.code === '23505' ? 'این نام دسته‌بندی قبلاً ثبت شده است.' : 'ذخیره دسته‌بندی انجام نشد. اطلاعات واردشده را بررسی کن.');
    else {
      setCategoryName(''); setCategoryParentId(''); setEditingCategoryId(null); setCategoryActive(true);
      setCategoryReload(v => v + 1);
    }
    setBusy(false);
  }

  async function updateProjectStatus(projectId: string, nextStatus: string) {
    if (!supabase) return;
    setProjectsError('');
    const { error: updateError } = await supabase.rpc('admin_update_project_status', { p_project_id: projectId, p_status: nextStatus });
    if (updateError) setProjectsError(updateError.code === '42501' ? 'مجوز تغییر وضعیت پروژه برای این حساب فعال نیست.' : 'تغییر وضعیت پروژه انجام نشد.');
    else setProjectReload(v => v + 1);
  }

  async function verifyAdmin(userId: string, userEmail: string) {
    if (!supabase) return;
    const { data, error: memberError } = await supabase.from('admin_members')
      .select('is_active, admin_roles(role_key)')
      .eq('user_id', userId).maybeSingle();
    if (memberError || !data || !data.is_active) {
      await supabase.auth.signOut(); setState('notAdmin'); return;
    }
    const { data: allowed, error: permissionError } = await supabase.rpc('admin_has_permission', { p_permission: 'dashboard.view' });
    if (permissionError || allowed !== true) {
      await supabase.auth.signOut(); setState('notAdmin'); return;
    }
    const roleData = data.admin_roles as unknown as { role_key: string } | null;
    const { data: permissionData } = await supabase.rpc('admin_my_permissions');
    setAdmin({ role: roleData?.role_key ?? 'admin', email: userEmail, permissions: (permissionData as string[]) || [] });
    setState('ready');
  }

  async function signIn(event: FormEvent) {
    event.preventDefault(); if (!supabase) return;
    setBusy(true); setError('');
    const { error: signInError } = await supabase.auth.signInWithPassword({ email: email.trim(), password });
    if (signInError) setError('ورود انجام نشد. ایمیل و رمز عبور را بررسی کن.');
    setBusy(false);
  }

  async function requestPasswordReset(event: FormEvent) {
    event.preventDefault(); if (!supabase) return;
    const normalizedEmail = email.trim();
    if (!normalizedEmail) { setError('ابتدا ایمیل حساب مدیریتی را وارد کن.'); return; }
    setBusy(true); setError(''); setResetNotice(false);
    const { error: resetError } = await supabase.auth.resetPasswordForEmail(normalizedEmail, { redirectTo: window.location.origin + '/' });
    if (resetError) {
      const message = resetError.message.toLowerCase();
      if (message.includes('rate limit') || message.includes('email rate')) setError('محدودیت ارسال ایمیل بازیابی فعال شده است. کمی بعد دوباره تلاش کن؛ درخواست‌های پی‌درپی این محدودیت را طولانی‌تر می‌کند.');
      else setError('ارسال ایمیل بازیابی انجام نشد. تنظیمات ایمیل و نشانی بازگشت در Supabase باید بررسی شود.');
    } else {
      setResetNotice(true);
      setError('اگر این ایمیل به حسابی در سامانه متصل باشد، پیام بازیابی برای آن ارسال می‌شود. پوشه هرزنامه را هم بررسی کن.');
    }
    setBusy(false);
  }

  async function requestMagicLink() {
    if (!supabase) return;
    const normalizedEmail = email.trim();
    if (!normalizedEmail) { setError('ابتدا ایمیل حساب مدیریتی را وارد کن.'); return; }
    setBusy(true); setError(''); setMagicLinkNotice(false);
    const { error: magicError } = await supabase.auth.signInWithOtp({
      email: normalizedEmail,
      options: { shouldCreateUser: false, emailRedirectTo: window.location.origin + '/' },
    });
    if (magicError) {
      const message = magicError.message.toLowerCase();
      if (message.includes('rate limit') || message.includes('email rate')) setError('محدودیت ارسال ایمیل فعال شده است. کمی بعد دوباره تلاش کن.');
      else setError('ارسال لینک ورود انجام نشد. تنظیمات ایمیل و نشانی بازگشت در Supabase را بررسی کن.');
    } else setMagicLinkNotice(true);
    setBusy(false);
  }

  async function signOut() { await supabase?.auth.signOut(); }

  async function saveNewPassword(event: FormEvent) {
    event.preventDefault(); if (!supabase) return;
    if (newPassword.length < 8) { setError('رمز جدید باید حداقل ۸ نویسه داشته باشد.'); return; }
    if (newPassword !== confirmPassword) { setError('تکرار رمز عبور با رمز جدید یکسان نیست.'); return; }
    setBusy(true); setError('');
    const { error: updateError } = await supabase.auth.updateUser({ password: newPassword });
    if (updateError) { setError('ثبت رمز جدید انجام نشد. لینک بازیابی ممکن است منقضی شده باشد؛ دوباره درخواست بده.'); setBusy(false); return; }
    await supabase.auth.signOut();
    setNewPassword(''); setConfirmPassword(''); setPassword(''); setState('signedOut');
    setError('رمز عبور با موفقیت تغییر کرد. حالا با رمز جدید وارد شو.');
    setBusy(false);
  }

  if (state === 'loading') return <div className="center-screen"><div className="loader"/><span>در حال بررسی دسترسی…</span></div>;
  if (state === 'configError') return <div className="center-screen"><div className="login-card"><Brand/><h1>تنظیم اتصال کامل نشده</h1><p>آدرس پروژه و کلید عمومی Supabase باید در متغیرهای محیطی پنل تنظیم شوند.</p><code>VITE_SUPABASE_URL</code><code>VITE_SUPABASE_PUBLISHABLE_KEY</code></div></div>;
  if (state === 'notAdmin') return <div className="center-screen"><div className="login-card"><Brand/><div className="lock-icon"><ShieldCheck/></div><h1>دسترسی مدیریتی وجود ندارد</h1><p>این حساب هنوز به‌عنوان مدیر مهارت و نیاز ثبت نشده یا دسترسی آن غیرفعال است.</p><button className="secondary full" onClick={() => { setState('signedOut'); setError(''); }}>بازگشت به ورود</button></div></div>;
  if (state === 'recovery') return <div className="center-screen"><form className="login-card" onSubmit={saveNewPassword}><Brand/><h1>تنظیم رمز عبور جدید</h1><p>برای حساب مدیریتی مهارت و نیاز یک رمز عبور جدید انتخاب کن.</p><label>رمز جدید</label><input className="password" type="password" value={newPassword} onChange={e=>setNewPassword(e.target.value)} placeholder="حداقل ۸ نویسه" autoComplete="new-password" minLength={8} required dir="ltr"/><label>تکرار رمز جدید</label><input className="password" type="password" value={confirmPassword} onChange={e=>setConfirmPassword(e.target.value)} placeholder="رمز را دوباره وارد کن" autoComplete="new-password" required dir="ltr"/>{error && <div className="error">{error}</div>}<button className="primary full" disabled={busy}>{busy ? 'در حال ذخیره…' : 'ثبت رمز جدید'}</button></form></div>;
  if (state === 'signedOut') return <div className="center-screen"><form className="login-card" onSubmit={forgotPassword ? requestPasswordReset : signIn}><Brand/>{forgotPassword ? <><h1>بازیابی رمز عبور</h1><p>ایمیل حساب مدیریتی را وارد کن تا لینک تنظیم رمز جدید برایت ارسال شود.</p><label>ایمیل</label><div className="input-wrap"><Mail size={18}/><input type="email" value={email} onChange={e=>setEmail(e.target.value)} placeholder="name@example.com" autoComplete="username" required dir="ltr"/></div>{error && <div className={resetNotice ? 'success-message' : 'error'}>{error}</div>}<button className="primary full" disabled={busy}>{busy ? 'در حال ارسال…' : 'ارسال لینک بازیابی'}</button><button type="button" className="text-button full" onClick={()=>{setForgotPassword(false);setError('');}}>بازگشت به ورود</button></> : <><h1>ورود مدیران</h1><p>برای ورود به پنل مدیریت مهارت و نیاز از حساب مدیریتی خود استفاده کن.</p><label>ایمیل</label><div className="input-wrap"><Mail size={18}/><input type="email" value={email} onChange={e=>setEmail(e.target.value)} placeholder="name@example.com" autoComplete="username" required dir="ltr"/></div><label>رمز عبور</label><input className="password" type="password" value={password} onChange={e=>setPassword(e.target.value)} placeholder="رمز عبور" autoComplete="current-password" required dir="ltr"/>{error && <div className="error">{error}</div>}<button className="primary full" disabled={busy}>{busy ? 'در حال ورود…' : 'ورود به پنل'}</button><button type="button" className="text-button full" onClick={()=>{setForgotPassword(true);setError('');}}>رمز عبور را فراموش کرده‌ام</button><button type="button" className="text-button full" onClick={requestMagicLink} disabled={busy}>{busy ? 'در حال ارسال…' : 'ورود بدون رمز عبور با لینک ایمیل'}</button>{magicLinkNotice && <div className="success-message">اگر این ایمیل به حساب مدیریتی فعال متصل باشد، لینک ورود یک‌بارمصرف برای آن ارسال می‌شود. صندوق ورودی و هرزنامه را بررسی کن.</div>}<small>ورود فقط برای حساب‌هایی مجاز است که مالک مهارت و نیاز قبلاً به آن‌ها دسترسی مدیریتی داده باشد.</small></>}</form></div>;

  const nav = [{icon:LayoutDashboard,label:'داشبورد'},{icon:Users,label:'کاربران'},{icon:Wrench,label:'استادکاران'},{icon:FolderKanban,label:'پروژه‌ها'},{icon:BadgeCheck,label:'تأیید مدارک'},{icon:BriefcaseBusiness,label:'دسته‌بندی‌ها'},{icon:Activity,label:'گزارش فعالیت'},{icon:MessageSquareWarning,label:'گزارش‌ها و نظرات'},{icon:Package,label:'انتشار نسخه برنامه'},{icon:Images,label:'رسانه‌ها'},...(admin?.role==='owner'?[{icon:UserCog,label:'مدیران'}]:[])];
  const formatDate = (value: string) => new Date(value).toLocaleDateString('fa-IR');
  const usersView = <section className="management-panel">
    <div className="management-heading"><div><h2>{activeSection === 'استادکاران' ? 'مدیریت استادکاران' : 'مدیریت کاربران'}</h2><p>{activeSection === 'استادکاران' ? 'فهرست واقعی حساب‌های استادکاری ثبت‌شده؛ جست‌وجو با نام یا شماره تلفن.' : 'فهرست حساب‌های ثبت‌شده در مهارت و نیاز؛ جست‌وجو با نام یا شماره تلفن.'}</p></div><div className="result-count">{usersPage ? usersPage.total.toLocaleString('fa-IR') : '—'} {activeSection === 'استادکاران' ? 'استادکار' : 'حساب'}</div></div>
    <form className="user-tools" onSubmit={e=>{e.preventDefault();setUserOffset(0);setAppliedUserSearch(userSearch.trim());setSelectedUser(null);}}>
      <div className="search-field"><Search size={18}/><input value={userSearch} onChange={e=>setUserSearch(e.target.value)} placeholder="جست‌وجوی نام یا شماره تلفن" /></div>
      {activeSection !== 'استادکاران' && <select aria-label="نوع حساب" value={userType} onChange={e=>{setUserType(e.target.value as 'all'|'user'|'worker');setUserOffset(0);setSelectedUser(null);}}>
        <option value="all">همه حساب‌ها</option><option value="user">کاربران عادی</option><option value="worker">حساب‌های استادکاری</option>
      </select>}
      <button className="primary search-submit" type="submit"><Search size={16}/> جست‌وجو</button>
    </form>
    {usersError && <div className="error">{usersError}</div>}
    {usersLoading ? <div className="loading-inline"><div className="loader"/>در حال دریافت فهرست کاربران…</div> : usersPage && usersPage.items.length ? <>
      <div className="table-wrap"><table className="data-table"><thead><tr><th>نام و نام خانوادگی</th><th>شماره تماس</th><th>نوع حساب</th><th>وضعیت استادکاری</th><th>شهر</th><th>تاریخ عضویت</th><th>جزئیات</th></tr></thead><tbody>
      {usersPage.items.map(user=><tr key={user.id} className={selectedUser?.id===user.id?'selected-row':''}><td><b>{user.display_name || 'بدون نام'}</b><small className="sub-cell">{user.id.slice(0,8)}…</small></td><td dir="ltr">{user.phone || 'ثبت نشده'}</td><td><span className={user.is_worker?'type-pill worker':'type-pill'}>{user.is_worker?'استادکار':'کاربر'}</span></td><td>{user.is_worker ? <span className={user.worker_available?'type-pill worker':'type-pill rejected'}>{user.worker_available?'فعال':'غیرفعال'}</span> : '—'}</td><td>{user.city ? user.city + (user.province ? '، '+user.province : '') : 'ثبت نشده'}</td><td>{formatDate(user.created_at)}</td><td><button className="detail-button" onClick={()=>setSelectedUser(selectedUser?.id===user.id?null:user)}>مشاهده</button></td></tr>)}
      </tbody></table></div>
      <div className="pagination"><span>نمایش {(userOffset+1).toLocaleString('fa-IR')} تا {Math.min(userOffset+usersPage.items.length,usersPage.total).toLocaleString('fa-IR')} از {usersPage.total.toLocaleString('fa-IR')}</span><div><button disabled={userOffset===0} onClick={()=>{setUserOffset(Math.max(0,userOffset-20));setSelectedUser(null);}}><ChevronRight size={16}/> قبلی</button><button disabled={userOffset+20>=usersPage.total} onClick={()=>{setUserOffset(userOffset+20);setSelectedUser(null);}}>بعدی <ChevronLeft size={16}/></button></div></div>
      {selectedUser && <div className="user-detail"><div className="detail-title"><UserRound size={20}/><b>جزئیات حساب</b></div><div className="detail-grid"><div><small>نام نمایشی</small><strong>{selectedUser.display_name || 'ثبت نشده'}</strong></div><div><small>شناسه حساب</small><strong dir="ltr">{selectedUser.id}</strong></div><div><small>شماره تلفن</small><strong dir="ltr">{selectedUser.phone || 'ثبت نشده'}</strong></div><div><small>نوع حساب</small><strong>{selectedUser.is_worker?'استادکار':'کاربر عادی'}</strong></div><div><small>محل فعالیت</small><strong>{selectedUser.city ? selectedUser.city + (selectedUser.province ? '، '+selectedUser.province : '') : 'ثبت نشده'}</strong></div><div><small>تاریخ عضویت</small><strong>{formatDate(selectedUser.created_at)}</strong></div>{selectedUser.is_worker&&<><div><small>وضعیت فعالیت</small><strong>{selectedUser.worker_available?'فعال و قابل نمایش':'غیرفعال و پنهان'}</strong></div><div><small>دلیل آخرین تغییر</small><strong>{selectedUser.admin_status_reason||'ثبت نشده'}</strong></div></>}</div>
        {selectedUser.is_worker ? <div className="review-actions" style={{flexWrap:'wrap',marginTop:16}}>
          {selectedUser.worker_available ? <button className="secondary reject-button" disabled={busy} onClick={()=>setWorkerAdminStatus(selectedUser,'deactivate')}>غیرفعال‌کردن استادکاری</button> : <button className="primary approve-button" disabled={busy} onClick={()=>setWorkerAdminStatus(selectedUser,'reactivate')}>فعال‌سازی استادکاری</button>}
          <button className="secondary reject-button" disabled={busy} onClick={()=>setWorkerAdminStatus(selectedUser,'downgrade')}>تبدیل نقش به کاربر</button>
        </div> : selectedUser.has_worker_profile ? <div className="review-actions" style={{marginTop:16}}><button className="primary approve-button" disabled={busy} onClick={()=>setWorkerAdminStatus(selectedUser,'restore_worker')}>بازگرداندن نقش استادکار</button></div> : null}
        <p className="detail-note">هر تغییر با دلیل، نام مدیر و زمان اجرا در گزارش فعالیت ثبت می‌شود. تبدیل نقش، حساب و اطلاعات قبلی را حذف نمی‌کند.</p></div>}
    </> : !usersError ? <div className="empty-state"><Users size={28}/><b>کاربری پیدا نشد</b><span>عبارت جست‌وجو یا فیلتر نوع حساب را تغییر بده.</span></div> : null}
  </section>;

  const categoriesView = <section className="management-panel">
    <div className="management-heading"><div><h2>مدیریت دسته‌بندی‌ها و زیر‌دسته‌ها</h2><p>اطلاعات از جدول اصلی دسته‌بندی‌های مهارت و نیاز خوانده می‌شود؛ تغییرات با ثبت گزارش مدیریتی ذخیره می‌شوند.</p></div><div className="result-count">{categoriesPage ? categoriesPage.total.toLocaleString('fa-IR') : '—'} مورد</div></div>
    <form className="user-tools" onSubmit={e=>{e.preventDefault();setAppliedCategorySearch(categorySearch.trim());}}>
      <div className="search-field"><Search size={18}/><input value={categorySearch} onChange={e=>setCategorySearch(e.target.value)} placeholder="جست‌وجوی دسته‌بندی یا زیر‌دسته" /></div>
      <button className="primary search-submit" type="submit"><Search size={16}/> جست‌وجو</button>
    </form>
    <form className="category-editor" onSubmit={saveCategory}>
      <div className="editor-title"><b>{editingCategoryId ? 'ویرایش دسته‌بندی' : 'افزودن دسته‌بندی جدید'}</b><span>تغییرات بلافاصله در کاتالوگ اصلی ذخیره می‌شود.</span></div>
      <div className="editor-fields">
        <input value={categoryName} onChange={e=>setCategoryName(e.target.value)} placeholder="نام دسته‌بندی" required />
        <select value={categoryParentId} onChange={e=>setCategoryParentId(e.target.value)}><option value="">دسته‌بندی اصلی</option>{(categoriesPage?.items || []).filter(item=>!item.parent_id && item.id!==editingCategoryId).map(item=><option key={item.id} value={item.id}>{item.name}</option>)}</select>
        <label className="active-toggle"><input type="checkbox" checked={categoryActive} onChange={e=>setCategoryActive(e.target.checked)}/> فعال</label>
        <button className="primary search-submit" disabled={busy}>{busy ? 'در حال ذخیره…' : editingCategoryId ? 'ذخیره ویرایش' : 'افزودن'}</button>
        {editingCategoryId && <button type="button" className="secondary cancel-edit" onClick={()=>{setEditingCategoryId(null);setCategoryName('');setCategoryParentId('');setCategoryActive(true);}}>انصراف</button>}
      </div>
    </form>
    {categoriesError && <div className="error">{categoriesError}</div>}
    {categoriesLoading ? <div className="loading-inline"><div className="loader"/>در حال دریافت دسته‌بندی‌ها…</div> : categoriesPage && categoriesPage.items.length ? <div className="table-wrap"><table className="data-table"><thead><tr><th>نام</th><th>نوع</th><th>دسته‌بندی مادر</th><th>وضعیت</th><th>عملیات</th></tr></thead><tbody>
      {categoriesPage.items.map(item=><tr key={item.id}><td><b>{item.name}</b></td><td>{item.parent_id ? 'زیر‌دسته' : 'اصلی'}</td><td>{item.parent_name || '—'}</td><td><span className={item.is_active?'type-pill worker':'type-pill'}>{item.is_active?'فعال':'غیرفعال'}</span></td><td><button type="button" className="detail-button" onClick={()=>{setEditingCategoryId(item.id);setCategoryName(item.name);setCategoryParentId(item.parent_id || '');setCategoryActive(item.is_active);}}>ویرایش</button></td></tr>)}
    </tbody></table></div> : !categoriesError ? <div className="empty-state"><BriefcaseBusiness size={28}/><b>دسته‌بندی‌ای پیدا نشد</b><span>عبارت جست‌وجو را تغییر بده.</span></div> : null}
  </section>;

  const projectStatusLabels: Record<string,string> = { draft:'پیش‌نویس', open:'باز', assigned:'واگذارشده', in_progress:'در حال انجام', completed:'تکمیل‌شده', cancelled:'لغوشده' };
  const projectsView = <section className="management-panel">
    <div className="management-heading"><div><h2>مدیریت پروژه‌ها و درخواست‌های کار</h2><p>فهرست پروژه‌های ثبت‌شده، اطلاعات درخواست‌دهنده و وضعیت جاری؛ تغییر وضعیت با ثبت گزارش مدیریتی انجام می‌شود.</p></div><div className="result-count">{projectsPage ? projectsPage.total.toLocaleString('fa-IR') : '—'} پروژه</div></div>
    <form className="user-tools" onSubmit={e=>{e.preventDefault();setProjectOffset(0);setAppliedProjectSearch(projectSearch.trim());}}>
      <div className="search-field"><Search size={18}/><input value={projectSearch} onChange={e=>setProjectSearch(e.target.value)} placeholder="جست‌وجوی عنوان، نام یا شماره درخواست‌دهنده" /></div>
      <select value={projectStatus} onChange={e=>{setProjectStatus(e.target.value);setProjectOffset(0);}}><option value="all">همه وضعیت‌ها</option>{Object.entries(projectStatusLabels).map(([key,label])=><option key={key} value={key}>{label}</option>)}</select>
      <button className="primary search-submit" type="submit"><Search size={16}/> جست‌وجو</button>
    </form>
    {projectsError && <div className="error">{projectsError}</div>}
    {projectsLoading ? <div className="loading-inline"><div className="loader"/>در حال دریافت پروژه‌ها…</div> : projectsPage && projectsPage.items.length ? <>
      <div className="table-wrap"><table className="data-table"><thead><tr><th>عنوان پروژه</th><th>درخواست‌دهنده</th><th>دسته‌بندی</th><th>شهر</th><th>بودجه</th><th>تاریخ</th><th>وضعیت</th></tr></thead><tbody>
      {projectsPage.items.map(project=><tr key={project.id}><td><b>{project.title}</b><small className="sub-cell">{project.description || ''}</small></td><td>{project.customer_name || 'بدون نام'}<small className="sub-cell" dir="ltr">{project.customer_phone || '—'}</small></td><td>{project.category_name || '—'}</td><td>{project.city ? project.city + (project.province ? '، '+project.province : '') : '—'}</td><td>{project.budget_min || project.budget_max ? [project.budget_min,project.budget_max].filter(Boolean).map(v=>Number(v).toLocaleString('fa-IR')).join(' تا ')+' تومان' : 'توافقی'}</td><td>{formatDate(project.created_at)}</td><td><select className="status-select" aria-label="وضعیت پروژه" value={project.status} onChange={e=>updateProjectStatus(project.id,e.target.value)}>{Object.entries(projectStatusLabels).map(([key,label])=><option key={key} value={key}>{label}</option>)}</select></td></tr>)}
      </tbody></table></div>
      <div className="pagination"><span>نمایش {(projectOffset+1).toLocaleString('fa-IR')} تا {Math.min(projectOffset+projectsPage.items.length,projectsPage.total).toLocaleString('fa-IR')} از {projectsPage.total.toLocaleString('fa-IR')}</span><div><button disabled={projectOffset===0} onClick={()=>setProjectOffset(Math.max(0,projectOffset-20))}><ChevronRight size={16}/> قبلی</button><button disabled={projectOffset+20>=projectsPage.total} onClick={()=>setProjectOffset(projectOffset+20)}>بعدی <ChevronLeft size={16}/></button></div></div>
    </> : !projectsError ? <div className="empty-state"><FolderKanban size={28}/><b>پروژه‌ای ثبت نشده است</b><span>با ثبت پروژه در اپلیکیشن، اطلاعات آن در این بخش نمایش داده می‌شود.</span></div> : null}
  </section>;

  const verificationTypeLabels:Record<string,string>={identity:'احراز هویت',documents:'مدارک مهارتی',field:'بازدید میدانی'};
  const verificationView=<section className="management-panel">
    <div className="management-heading"><div><h2>بررسی و تأیید استادکاران</h2><p>درخواست‌های احراز هویت، مدارک مهارتی و بازدید میدانی را بررسی و نتیجه را ثبت کن.</p></div><div className="result-count">{verificationItems.length.toLocaleString('fa-IR')} مورد</div></div>
    <div className="user-tools"><div className="search-field"><Search size={18}/><input value={verificationSearch} onChange={e=>setVerificationSearch(e.target.value)} placeholder="جست‌وجوی نام، تلفن یا تخصص"/></div>
      <select value={verificationStatus} onChange={e=>setVerificationStatus(e.target.value)}><option value="pending">در انتظار بررسی</option><option value="approved">تأییدشده</option><option value="rejected">ردشده</option><option value="all">همه وضعیت‌ها</option></select>
      <select value={verificationType} onChange={e=>setVerificationType(e.target.value)}><option value="all">همه انواع</option><option value="identity">احراز هویت</option><option value="documents">مدارک مهارتی</option><option value="field">بازدید میدانی</option></select>
      <button className="secondary media-refresh" onClick={()=>setVerificationReload(v=>v+1)}><RefreshCw size={16}/> تازه‌سازی</button>
    </div>
    {verificationError&&<div className="error">{verificationError}</div>}
    {verificationLoading?<div className="loading-inline"><div className="loader"/>در حال دریافت درخواست‌ها…</div>:verificationItems.length?<div className="verification-list">{verificationItems.map(item=><article className="verification-card" key={item.id}>
      <div className="verification-top"><div><b>{item.worker_name||'استادکار بدون نام'}</b><small dir="ltr">{item.phone||'شماره ثبت نشده'}</small></div><span className={item.status==='approved'?'type-pill worker':item.status==='rejected'?'type-pill rejected':'type-pill'}>{item.status==='pending'?'در انتظار بررسی':item.status==='approved'?'تأییدشده':'ردشده'}</span></div>
      <div className="detail-grid"><div><small>نوع درخواست</small><strong>{verificationTypeLabels[item.verification_type]}</strong></div><div><small>تخصص</small><strong>{item.profession||'ثبت نشده'}</strong></div><div><small>زمان ثبت</small><strong>{formatDate(item.created_at)}</strong></div><div><small>نتیجه قبلی</small><strong>{item.verified_at?formatDate(item.verified_at):'بررسی نشده'}</strong></div></div>
      {item.notes&&<p className="detail-note">یادداشت قبلی: {item.notes}</p>}
      {item.status==='pending'&&<><textarea className="review-note" value={verificationNote[item.id]||''} onChange={e=>setVerificationNote(v=>({...v,[item.id]:e.target.value}))} placeholder="یادداشت بررسی (اختیاری)"/><div className="review-actions"><button className="primary approve-button" onClick={()=>reviewVerification(item,'approved')}><CheckCircle2 size={16}/> تأیید</button><button className="secondary reject-button" onClick={()=>reviewVerification(item,'rejected')}><XCircle size={16}/> رد درخواست</button></div></>}
    </article>)}</div>:!verificationError?<div className="empty-state"><ClipboardCheck size={28}/><b>درخواستی برای بررسی وجود ندارد</b><span>هنوز هیچ رکوردی در جدول تأییدها ثبت نشده است. پس از ثبت درخواست احراز یا مدارک در اپلیکیشن، اینجا نمایش داده می‌شود.</span></div>:null}
    <p className="detail-note">توجه: در پایگاه داده فعلی، جدول درخواست‌های تأیید وجود دارد اما فعلاً خالی است و مخزن جداگانه‌ای برای فایل مدارک ایجاد نشده؛ بنابراین این بخش نتیجه بررسی رکوردهای ثبت‌شده را مدیریت می‌کند، نه پیش‌نمایش فایل‌های بارگذاری‌شده.</p>
  </section>;

  const releasesView=<section className="management-panel">
    <div className="management-heading"><div><h2>مدیریت انتشار نسخه اندروید</h2><p>فایل APK را بارگذاری کن تا آخرین نسخه به‌صورت خودکار در سایت اصلی برای دانلود قرار بگیرد.</p></div><div className="result-count">حداکثر ۱۰۰ مگابایت</div></div>
    <form className="release-form" onSubmit={publishAppRelease}>
      <div className="release-fields"><label>شماره نسخه<input required value={releaseVersion} onChange={e=>setReleaseVersion(e.target.value)} placeholder="مثلاً 0.5.8" dir="ltr"/></label><label>شماره ساخت<input required type="number" min="1" step="1" value={releaseBuild} onChange={e=>setReleaseBuild(e.target.value)} placeholder="مثلاً 68" dir="ltr"/></label></div>
      <label className="release-label">توضیحات تغییرات<textarea value={releaseNotes} onChange={e=>setReleaseNotes(e.target.value)} rows={3} maxLength={5000} placeholder="امکانات جدید، اصلاح خطاها و تغییرات این نسخه…"/></label>
      <label className="release-file"><Package size={22}/><span><b>{releaseFile?releaseFile.name:'انتخاب فایل APK'}</b><small>{releaseFile?(releaseFile.size/1024/1024).toFixed(1)+' مگابایت':'فقط فایل با پسوند apk، حداکثر ۱۰۰ مگابایت'}</small></span><input id="release-apk-file" type="file" accept=".apk,application/vnd.android.package-archive" required onChange={e=>setReleaseFile(e.target.files?.[0]||null)}/></label>
      {releaseError&&<div className="error">{releaseError}</div>}{releaseSuccess&&<div className="success-message">{releaseSuccess}</div>}
      <button className="primary release-submit" type="submit" disabled={busy||!releaseFile}><Package size={17}/>{busy?'در حال بارگذاری و انتشار…':'انتشار و قرار دادن در سایت'}</button>
      <p className="detail-note">پس از انتشار، لینک دانلود سایت به نسخه جدید اشاره می‌کند. نسخه‌های قبلی در تاریخچه باقی می‌مانند. پیش از انتشار مطمئن شو APK با امضای رسمی مهارت و نیاز ساخته شده است.</p>
    </form>
    <div className="section-title">تاریخچه نسخه‌های منتشرشده</div>
    {releaseLoading?<div className="loading-inline"><div className="loader"/>در حال دریافت تاریخچه…</div>:releaseHistory.length?<div className="table-wrap"><table className="data-table"><thead><tr><th>نسخه</th><th>ساخت</th><th>حجم</th><th>تاریخ انتشار</th><th>وضعیت</th></tr></thead><tbody>{releaseHistory.map(item=><tr key={item.id}><td dir="ltr"><b>{item.version}</b></td><td dir="ltr">{item.build_number}</td><td>{(Number(item.file_size)/1024/1024).toFixed(1)} MB</td><td>{new Date(item.published_at).toLocaleString('fa-IR')}</td><td><span className={item.is_current?'type-pill worker':'type-pill'}>{item.is_current?'آخرین نسخه':'نسخه قبلی'}</span></td></tr>)}</tbody></table></div>:!releaseError?<div className="empty-state"><Package size={27}/><b>هنوز نسخه‌ای منتشر نشده است</b><span>پس از اولین بارگذاری، تاریخچه اینجا نمایش داده می‌شود.</span></div>:null}
  </section>;

  const feedbackView=<section className="management-panel">
    <div className="management-heading"><div><h2>مدیریت نظرها و گزارش‌های استادکاران</h2><p>گزارش‌های کاربران را پیگیری کن و در صورت نیاز نظرهای نامناسب را از دید عموم پنهان کن.</p></div><div className="result-count">{feedbackReports.length.toLocaleString('fa-IR')} گزارش</div></div>
    <div className="user-tools"><div className="search-field"><Search size={18}/><input value={feedbackSearch} onChange={e=>setFeedbackSearch(e.target.value)} placeholder="جست‌وجوی نام یا شماره استادکار و گزارش‌دهنده"/></div>
      <select value={feedbackStatus} onChange={e=>setFeedbackStatus(e.target.value)}><option value="pending">گزارش‌های جدید</option><option value="reviewing">در حال بررسی</option><option value="resolved">رسیدگی‌شده</option><option value="dismissed">ردشده</option><option value="all">همه گزارش‌ها</option></select>
      <button className="secondary media-refresh" onClick={()=>setFeedbackReload(v=>v+1)}><RefreshCw size={16}/> تازه‌سازی</button></div>
    {feedbackError&&<div className="error">{feedbackError}</div>}
    {feedbackLoading?<div className="loading-inline"><div className="loader"/>در حال دریافت اطلاعات…</div>:<>
      <div className="section-title">گزارش‌های تخلف و مشکل</div>
      {feedbackReports.length?<div className="verification-list">{feedbackReports.map(item=><article className="verification-card" key={item.id}>
        <div className="verification-top"><div><b>{item.worker_name||'استادکار'}</b><small dir="ltr">{item.worker_phone||'شماره ثبت نشده'}</small></div><span className={item.status==='resolved'?'type-pill worker':item.status==='dismissed'?'type-pill rejected':'type-pill'}>{item.status==='pending'?'جدید':item.status==='reviewing'?'در حال بررسی':item.status==='resolved'?'رسیدگی‌شده':'ردشده'}</span></div>
        <div className="detail-grid"><div><small>علت گزارش</small><strong>{({fraud:'کلاهبرداری',harassment:'مزاحمت یا آزار',false_information:'اطلاعات نادرست',poor_quality:'کیفیت نامناسب',inappropriate_behavior:'رفتار نامناسب',other:'سایر موارد'} as Record<string,string>)[item.reason]||item.reason}</strong></div><div><small>گزارش‌دهنده</small><strong>{item.reporter_name||item.reporter_phone||'کاربر'}</strong></div><div><small>زمان ثبت</small><strong>{formatDate(item.created_at)}</strong></div></div>
        {item.details&&<p className="detail-note">{item.details}</p>}{item.admin_note&&<p className="detail-note">یادداشت مدیر: {item.admin_note}</p>}
        <div className="review-actions"><button className="secondary" disabled={busy||item.status==='reviewing'} onClick={()=>updateWorkerReport(item,'reviewing')}>شروع بررسی</button><button className="primary approve-button" disabled={busy||item.status==='resolved'} onClick={()=>updateWorkerReport(item,'resolved')}>ثبت رسیدگی</button><button className="secondary reject-button" disabled={busy||item.status==='dismissed'} onClick={()=>updateWorkerReport(item,'dismissed')}>رد گزارش</button></div>
      </article>)}</div>:<div className="empty-state"><Flag size={26}/><b>گزارشی در این وضعیت وجود ندارد</b><span>گزارش‌های کاربران در این قسمت نمایش داده می‌شوند.</span></div>}
      <div className="section-title">نظرهای ثبت‌شده</div>
      {feedbackReviews.length?<div className="verification-list">{feedbackReviews.map(item=><article className="verification-card" key={item.id}>
        <div className="verification-top"><div><b>{item.worker_name||'استادکار'}</b><small>{item.customer_name||'کاربر'} · {formatDate(item.created_at)}</small></div><span className={item.is_visible?'type-pill worker':'type-pill rejected'}>{item.is_visible?'نمایش عمومی':'پنهان‌شده'}</span></div>
        <div className="detail-grid"><div><small>امتیاز</small><strong>{'★'.repeat(Math.max(0,Math.min(5,item.rating)))} ({item.rating} از ۵)</strong></div><div><small>شماره استادکار</small><strong dir="ltr">{item.worker_phone||'—'}</strong></div></div>
        {item.comment&&<p className="detail-note">{item.comment}</p>}{item.moderation_reason&&<p className="detail-note">دلیل مدیریت: {item.moderation_reason}</p>}
        <div className="review-actions"><button className={item.is_visible?'secondary reject-button':'primary approve-button'} disabled={busy} onClick={()=>setWorkerReviewVisibility(item,!item.is_visible)}>{item.is_visible?'پنهان‌کردن نظر':'بازگرداندن نظر'}</button></div>
      </article>)}</div>:<div className="empty-state"><Star size={26}/><b>نظری برای نمایش وجود ندارد</b><span>پس از ثبت نظر توسط کاربران، اینجا قابل مدیریت است.</span></div>}
    </>}
  </section>;

  const activityView=<section className="management-panel">
    <div className="management-heading"><div><h2>گزارش فعالیت مدیران</h2><p>تاریخچه تغییرات و عملیات مدیریتی ثبت‌شده در مهارت و نیاز.</p></div><div className="result-count">{activityTotal.toLocaleString('fa-IR')} رویداد</div></div>
    {activityError&&<div className="error">{activityError}</div>}
    {activityLoading?<div className="loading-inline"><div className="loader"/>در حال دریافت گزارش‌ها…</div>:activityItems.length?<div className="table-wrap"><table className="data-table"><thead><tr><th>مدیر</th><th>عملیات</th><th>بخش هدف</th><th>جزئیات</th><th>زمان</th></tr></thead><tbody>{activityItems.map(item=><tr key={item.id}><td>{item.actor_email||'حساب حذف‌شده'}</td><td><b dir="ltr">{item.action}</b></td><td>{item.target_type||'—'}<small className="sub-cell" dir="ltr">{item.target_id||''}</small></td><td><span className="audit-details">{JSON.stringify(item.details||{})}</span></td><td>{new Date(item.created_at).toLocaleString('fa-IR')}</td></tr>)}</tbody></table></div>:!activityError?<div className="empty-state"><ScrollText size={28}/><b>گزارشی ثبت نشده است</b><span>با انجام عملیات مدیریتی، رویدادها در این فهرست ثبت می‌شوند.</span></div>:null}
    <div className="pagination"><span>نمایش {Math.min(activityOffset+1,activityTotal).toLocaleString('fa-IR')} تا {Math.min(activityOffset+activityItems.length,activityTotal).toLocaleString('fa-IR')} از {activityTotal.toLocaleString('fa-IR')}</span><div><button disabled={activityOffset===0} onClick={()=>setActivityOffset(Math.max(0,activityOffset-50))}><ChevronRight size={16}/> قبلی</button><button disabled={activityOffset+50>=activityTotal} onClick={()=>setActivityOffset(activityOffset+50)}>بعدی <ChevronLeft size={16}/></button></div></div>
  </section>;

  const permissionOptions=[['dashboard.view','مشاهده داشبورد'],['users.view','مشاهده کاربران'],['users.manage','مدیریت کاربران'],['workers.view','مشاهده استادکاران'],['workers.verify','بررسی مدارک استادکاران'],['projects.view','مشاهده پروژه‌ها'],['projects.moderate','مدیریت پروژه‌ها'],['catalog.manage','مدیریت دسته‌بندی‌ها'],['media.view','مشاهده رسانه‌ها'],['media.manage','حذف رسانه‌ها با ثبت دلیل'],['audit.view','مشاهده گزارش فعالیت'],['support.manage','مدیریت پشتیبانی'],['reviews.moderate','مدیریت نظرات'],['app.release.manage','انتشار نسخه برنامه']];
  const roleOptions=[['super_admin','مدیر کل'],['content_moderator','ناظر محتوا'],['support_operator','اپراتور پشتیبانی'],['user_operator','اپراتور کاربران'],['worker_verifier','کارشناس تأیید استادکار']];
  const adminsView=<section className="management-panel">
    <div className="management-heading"><div><h2>مدیریت مدیران و سطح دسترسی</h2><p>این بخش فقط برای مالک اصلی قابل مشاهده است. مالک اصلی قابل حذف یا تنزل سطح دسترسی نیست.</p></div><div className="result-count">{admins.length.toLocaleString('fa-IR')} مدیر</div></div>
    <form className="category-editor" onSubmit={inviteAdmin}><div className="editor-title"><b>ثبت مدیر جدید</b><span>دعوت‌نامه ورود به ایمیل مدیر ارسال می‌شود.</span></div><div className="editor-fields"><input type="email" required value={inviteEmail} onChange={e=>setInviteEmail(e.target.value)} placeholder="ایمیل مدیر جدید" dir="ltr"/><select value={inviteRole} onChange={e=>setInviteRole(e.target.value)}>{roleOptions.map(([key,label])=><option key={key} value={key}>{label}</option>)}</select><button className="primary search-submit" disabled={busy}><UserPlus size={16}/>{busy?'در حال ارسال…':'دعوت مدیر'}</button></div><div className="permission-grid">{permissionOptions.map(([key,label])=><label key={key}><input type="checkbox" checked={!!invitePermissions[key]} onChange={e=>setInvitePermissions(v=>({...v,[key]:e.target.checked}))}/>{label}</label>)}</div></form>
    {adminsError&&<div className="error">{adminsError}</div>}
    {adminsLoading?<div className="loading-inline"><div className="loader"/>در حال دریافت مدیران…</div>:<div className="table-wrap"><table className="data-table"><thead><tr><th>ایمیل</th><th>نقش</th><th>وضعیت</th><th>تاریخ ثبت</th><th>عملیات</th></tr></thead><tbody>{admins.map(member=><tr key={member.user_id}><td dir="ltr">{member.email||member.user_id}</td><td>{member.role_name}</td><td><span className={member.is_active?'type-pill worker':'type-pill rejected'}>{member.is_active?'فعال':'غیرفعال'}</span></td><td>{formatDate(member.created_at)}</td><td>{member.role_key==='owner'?<span className="owner-lock"><ShieldCheck size={15}/> مالک اصلی</span>:<button className="detail-button" onClick={()=>{setSelectedAdmin(member);setAdminRole(member.role_key);setAdminActive(member.is_active);setAdminPermissions(member.permissions||member.overrides||{});}}>تنظیم دسترسی</button>}</td></tr>)}</tbody></table></div>}
    {selectedAdmin&&<form className="category-editor admin-edit" onSubmit={saveAdminMember}><div className="editor-title"><b>تنظیم دسترسی {selectedAdmin.email}</b><button type="button" className="detail-button" onClick={()=>setSelectedAdmin(null)}>بستن</button></div><div className="editor-fields"><select value={adminRole} onChange={e=>setAdminRole(e.target.value)}>{roleOptions.map(([key,label])=><option key={key} value={key}>{label}</option>)}</select><label className="active-toggle"><input type="checkbox" checked={adminActive} onChange={e=>setAdminActive(e.target.checked)}/> دسترسی فعال</label><button className="primary search-submit" disabled={busy}>{busy?'در حال ذخیره…':'ذخیره تغییرات'}</button><button type="button" className="secondary reject-button" disabled={busy} onClick={()=>removeAdminMember(selectedAdmin)}>حذف دسترسی مدیر</button></div><div className="permission-grid">{permissionOptions.map(([key,label])=><label key={key}><input type="checkbox" checked={adminPermissions[key]??false} onChange={e=>setAdminPermissions(v=>({...v,[key]:e.target.checked}))}/>{label}</label>)}</div><p className="detail-note">علامت‌زدن مجوزها، دسترسی مستقیم همان مدیر را تعیین می‌کند و نقش انتخاب‌شده نیز مبنای مجوزهای پیش‌فرض است.</p></form>}
  </section>;

  const mediaView = <section className="management-panel">
    <div className="management-heading"><div><h2>مدیریت رسانه‌ها و فایل‌ها</h2><p>تصاویر پروفایل، نمونه‌کارهای استادکاران و تصاویر پروژه‌ها را جداگانه بررسی کن.</p></div><div className="result-count">{mediaPage ? mediaPage.total.toLocaleString('fa-IR') : '—'} فایل</div></div>
    <form className="user-tools" onSubmit={e=>{e.preventDefault();setAppliedMediaSearch(mediaSearch.trim());}}>
      <div className="search-field"><Search size={18}/><input value={mediaSearch} onChange={e=>setMediaSearch(e.target.value)} placeholder="جست‌وجوی نام، شماره، عنوان پروژه یا مسیر فایل" /></div>
      <button className="primary search-submit" type="submit"><Search size={16}/> جست‌وجو</button>
      <button className="secondary media-refresh" type="button" onClick={()=>setMediaReload(v=>v+1)}><RefreshCw size={16}/> تازه‌سازی</button>
    </form>
    <div className="media-filter-row">
      <label htmlFor="media-bucket">نوع رسانه</label>
      <select id="media-bucket" className="media-bucket-select" value={selectedMediaBucket} onChange={e=>setSelectedMediaBucket(e.target.value)}>
        <option value="profile-photos">تصاویر پروفایل</option>
        <option value="worker-portfolio">نمونه‌کارهای استادکاران</option>
        <option value="project-images">تصاویر پروژه‌ها</option>
      </select>
      <span className="media-security-note"><ShieldCheck size={15}/> مخزن نمونه‌کار و پروژه خصوصی است؛ پیش‌نمایش با لینک موقت امن نمایش داده می‌شود.</span>
    </div>
    {mediaError && <div className="error">{mediaError}</div>}
    {mediaLoading ? <div className="loading-inline"><div className="loader"/>در حال دریافت تصاویر…</div> : mediaPage && mediaPage.items.length ? <div className="media-grid">{mediaPage.items.map(item=>{
      const imageUrl = mediaSignedUrls[item.id];
      return <article className="media-card" key={item.id}><a href={imageUrl || undefined} target="_blank" rel="noreferrer" className="media-preview">{imageUrl ? <img src={imageUrl} alt={item.media_title || 'تصویر'} loading="lazy"/> : <FileImage size={34}/>}<span><Images size={15}/> مشاهده تصویر</span></a><div className="media-meta"><b>{item.media_title}</b><small>{item.owner_name || 'صاحب حساب نامشخص'}</small><small dir="ltr">{item.owner_phone || 'شماره ثبت نشده'}</small><small>{new Date(item.created_at).toLocaleDateString('fa-IR')}</small><small className="media-path" dir="ltr">{item.object_name}</small>{(admin?.role==='owner'||admin?.permissions.includes('media.manage'))&&<button type="button" className="secondary reject-button media-delete-button" disabled={busy} onClick={()=>deleteManagedMedia(item)}>حذف با ثبت دلیل</button>}</div></article>;
    })}</div> : !mediaError ? <div className="empty-state"><Images size={28}/><b>فایلی برای نمایش وجود ندارد</b><span>هنوز تصویری در این مخزن بارگذاری نشده است.</span></div> : null}
    <p className="detail-note">فعلاً پنل امکان مشاهده و شناسایی فایل‌ها را دارد. حذف یا رد تصویر تا زمان افزودن دلیل اقدام و ثبت گزارش مدیریتی غیرفعال است.</p>
  </section>;

  return <div className="app-shell"><aside className="sidebar"><Brand/><div className="side-label">مدیریت سامانه</div>{nav.filter(item=>{
 const needed:Record<string,string>={'داشبورد':'dashboard.view','کاربران':'users.view','استادکاران':'workers.view','پروژه‌ها':'projects.view','تأیید مدارک':'workers.verify','دسته‌بندی‌ها':'catalog.manage','گزارش فعالیت':'audit.view','گزارش‌ها و نظرات':'reviews.moderate','انتشار نسخه برنامه':'app.release.manage','رسانه‌ها':'media.view','مدیران':'admins.manage'};
 return item.label==='مدیران' ? admin?.role==='owner' : admin?.role==='owner' || !!admin?.permissions.includes(needed[item.label]);
 }).map(item=><button key={item.label} onClick={()=>setActiveSection(item.label)} className={activeSection===item.label?'nav-item active':'nav-item'}><item.icon size={18}/>{item.label}</button>)}<div className="side-bottom"><div className="user-chip"><div className="avatar">{admin?.email.slice(0,1).toUpperCase()}</div><div><b>{admin?.email}</b><small>{admin?.role==='owner'?'مالک اصلی':'مدیر سامانه'}</small></div></div><button className="logout" onClick={signOut}><LogOut size={17}/> خروج از حساب</button></div></aside><main className="main"><header className="topbar"><div><span className="eyebrow">MAHARAT O NIAZ CONTROL CENTER</span><h1>{activeSection} مدیریت</h1></div><div className="top-actions"><div className="secure"><ShieldCheck size={17}/> اتصال امن</div><button className="mobile-logout" onClick={signOut}><LogOut size={16}/> خروج</button></div></header>
  {activeSection==='داشبورد' ? <><section className="welcome"><div><h2>به پنل مدیریت مهارت و نیاز خوش آمدی</h2><p>آمار سامانه به‌صورت زنده از پایگاه داده دریافت می‌شود. برای مدیریت جزئیات هر بخش، از منوی کناری استفاده کن.</p></div><div className="welcome-mark"><Wrench size={34}/></div></section><div className="section-title">نمای کلی سامانه</div><div className="stats"><div className="stat"><Users/><span>کاربران</span><strong>{stats?stats.users:'—'}</strong><small>کل حساب‌های ثبت‌شده</small></div><div className="stat"><Wrench/><span>استادکاران</span><strong>{stats?stats.workers:'—'}</strong><small>پروفایل‌های استادکاری</small></div><div className="stat"><FolderKanban/><span>پروژه‌ها</span><strong>{stats?stats.projects:'—'}</strong><small>کل پروژه‌های ثبت‌شده</small></div><div className="stat"><BadgeCheck/><span>در انتظار بررسی</span><strong>{stats?stats.pending_verifications:'—'}</strong><small>در انتظار بررسی</small></div></div>{statsLoading&&<div className="notice"><Activity size={20}/><div><b>در حال دریافت آمار</b><p>اطلاعات داشبورد از پایگاه داده خوانده می‌شود.</p></div></div>}{statsError&&<div className="error">{statsError}</div>}<div className="notice"><ShieldCheck size={20}/><div><b>کنترل دسترسی فعال است</b><p>ورود با رمز عبور یا لینک یک‌بارمصرف ایمیل انجام می‌شود و دسترسی هر مدیر بر اساس نقش و مجوزهای ثبت‌شده در Supabase کنترل می‌شود.</p></div></div></> : (activeSection==='کاربران' || activeSection==='استادکاران') ? usersView : activeSection==='رسانه‌ها' ? mediaView : activeSection==='دسته‌بندی‌ها' ? categoriesView : activeSection==='پروژه‌ها' ? projectsView : activeSection==='تأیید مدارک' ? verificationView : activeSection==='گزارش فعالیت' ? activityView : activeSection==='گزارش‌ها و نظرات' ? feedbackView : activeSection==='انتشار نسخه برنامه' ? releasesView : activeSection==='مدیران' && admin?.role==='owner' ? adminsView : <section className="section-placeholder"><div className="placeholder-icon"><Activity size={25}/></div><h2>{activeSection}</h2><p>بخش {activeSection} هنوز به داده‌های واقعی متصل نشده است. انتخاب این گزینه اکنون کار می‌کند؛ پیاده‌سازی امکانات و اتصال امن آن به پایگاه داده در مرحله بعد انجام می‌شود.</p><button className="secondary" onClick={()=>setActiveSection('داشبورد')}>بازگشت به داشبورد</button></section>}</main></div>;
}

function Brand() { return <div className="brand"><div className="brand-icon"><Wrench size={22}/></div><div><b>مهارت و نیاز</b><small>پنل مدیریت</small></div></div>; }

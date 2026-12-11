"use client";

import { useEffect, useState } from "react";
import { Menu, Search, Bell, Plus, LockKeyhole, Home, MessageCircle, Radio, Sparkles, Heart, MessageSquare, Repeat2, Gift, Bookmark, Settings, ShieldCheck, Users, Bot, Gem, Wallet, UserRound, Compass, Hash, X, Copy, ChevronLeft, Image as ImageIcon, Smile, Sun, Moon, Send, PenLine } from "lucide-react";

const stories = ["يوسف", "EMP News", "Mona", "Tech Hub", "Ahmed", "Space" ];
const seedPosts = [
  { name: "EMP Space", handle: "@empspace", time: "منذ ١٥ دقيقة", badge: true, text: "أهلًا بك في مساحة جديدة للتواصل والإبداع. ✨\nهنا هتقدر تتواصل مع أصحابك، تتابع القنوات، تشارك أفكارك، وتكتشف أدوات ذكية — كل ده في مكان واحد. دي مجرد البداية!", likes: 128, comments: 24, shares: 9, avatar: "E" },
  { name: "Tech Hub", handle: "@techhub", time: "منذ ساعة", badge: false, text: "المستقبل مش مجرد تقنية جديدة؛ المستقبل هو إزاي نستخدم التقنية علشان نقرّب المسافات ونفتح فرص أكتر للكل. 🚀", likes: 76, comments: 12, shares: 5, avatar: "T" },
];

export default function HomePage() {
  const [drawerOpen, setDrawerOpen] = useState(false);
  const [activeTab, setActiveTab] = useState("Feed");
  const [liked, setLiked] = useState<number[]>([]);
  const [query, setQuery] = useState("");
  const [theme, setTheme] = useState<"dark" | "light">("dark");
  const [posts, setPosts] = useState(seedPosts);
  const [postsReady, setPostsReady] = useState(false);
  const [composerOpen, setComposerOpen] = useState(false);
  const [draft, setDraft] = useState("");
  const [notice, setNotice] = useState("");

  useEffect(() => {
    const savedTheme = window.localStorage.getItem("emp-space-theme");
    if (savedTheme === "light" || savedTheme === "dark") setTheme(savedTheme);
  }, []);

  useEffect(() => {
    document.documentElement.dataset.theme = theme;
    window.localStorage.setItem("emp-space-theme", theme);
  }, [theme]);
  const nav = [
    { id: "Chats", label: "المحادثات", icon: MessageCircle },
    { id: "Feed", label: "الرئيسية", icon: Home },
    { id: "Channels", label: "القنوات", icon: Radio },
    { id: "EMP AI", label: "EMP AI", icon: Sparkles },
  ];
  const toggleLike = (index: number) => setLiked((old) => old.includes(index) ? old.filter((x) => x !== index) : [...old, index]);
  useEffect(() => { const saved = window.localStorage.getItem("emp-space-posts"); if (saved) { try { setPosts(JSON.parse(saved)); } catch { window.localStorage.removeItem("emp-space-posts"); } } setPostsReady(true); }, []);
  useEffect(() => { if (postsReady) window.localStorage.setItem("emp-space-posts", JSON.stringify(posts)); }, [posts, postsReady]);
  const publishPost = () => { const value = draft.trim(); if (!value) return; setPosts((old) => [{ name: "Youssef Ali", handle: "@youssef", time: "الآن", badge: false, text: value, likes: 0, comments: 0, shares: 0, avatar: "Y" }, ...old]); setDraft(""); setComposerOpen(false); setNotice("تم حفظ المنشور على هذا الجهاز"); window.setTimeout(() => setNotice(""), 2500); };

  return (
    <div className="app-shell">
      <header className="topbar">
        <button className="icon-btn mobile-only" aria-label="فتح القائمة" onClick={() => setDrawerOpen(true)}><Menu size={19}/></button>
        <div className="brand"><div className="brand-mark">E</div><div className="brand-name">EMP Space <LockKeyhole className="secure" size={13} /></div></div>
        <label className="search"><Search size={17}/><input value={query} onChange={(e) => setQuery(e.target.value)} placeholder="ابحث عن أشخاص، منشورات، قنوات..." /></label>
        <button className="icon-btn theme-toggle" aria-label={theme === "dark" ? "تفعيل الوضع النهاري" : "تفعيل الوضع الليلي"} title={theme === "dark" ? "الوضع النهاري" : "الوضع الليلي"} onClick={() => setTheme((current) => current === "dark" ? "light" : "dark")}>{theme === "dark" ? <Sun size={18}/> : <Moon size={18}/>}</button>
        <div className="top-actions"><button className="icon-btn" aria-label="الإشعارات"><Bell size={18}/></button><button className="icon-btn" aria-label="القائمة" onClick={() => setDrawerOpen(true)}><Menu size={18}/></button></div>
      </header>

      <div className="main-grid">
        {activeTab === "Feed" ? <main>
          <section className="welcome"><div className="eyebrow">مساحتك. مجتمعك. عالمك.</div><h1>كل حاجة بتبدأ من هنا ✨</h1><p>اتواصل، شارك أفكارك، واكتشف مجتمعات جديدة في EMP Space.</p><span className="welcome-tag">نسخة التأسيس · EMP Ecosystem</span></section>
          <div className="section-head"><div><div className="section-title">القصص</div><div className="eyebrow">شوف آخر لحظات مجتمعك</div></div><button className="chip"><Plus size={13} style={{display:"inline",verticalAlign:"middle"}}/> أضف قصة</button></div>
          <div className="stories">{stories.map((story, i) => <div className="story" key={story}><div className="story-ring"><span>{i === 0 ? "＋" : ["📰","M","⚡","A","✦"][i-1]}</span></div><small>{story}</small></div>)}</div>
          <section className="composer"><div className="composer-row"><div className="avatar">Y</div><button className="composer-placeholder" onClick={() => setComposerOpen(true)}>إيه اللي في بالك؟ شارك مجتمعك...</button></div><div className="composer-actions"><button className="chip"><ImageIcon size={13} style={{display:"inline",verticalAlign:"middle"}}/> صورة</button><button className="chip"><Smile size={13} style={{display:"inline",verticalAlign:"middle"}}/> شعور</button><button className="chip" style={{marginRight:"auto"}} onClick={() => setComposerOpen(true)}>اكتب منشورًا <Send size={13} style={{display:"inline",verticalAlign:"middle"}}/></button></div></section>
          <div className="section-head"><div><div className="section-title">آخر المنشورات</div><div className="eyebrow">محتوى من مجتمع EMP Space</div></div><button className="chip">الأحدث <ChevronLeft size={12} style={{display:"inline",verticalAlign:"middle"}}/></button></div>
          {posts.filter(p => !query || (p.name+p.handle+p.text).toLowerCase().includes(query.toLowerCase())).map((post, i) => <article className="post" key={post.handle}><div className="post-head"><div className="avatar">{post.avatar}</div><div><div className="post-author">{post.name} {post.badge && <ShieldCheck className="verified" size={14} style={{display:"inline",verticalAlign:"middle"}}/>}</div><div className="post-meta">{post.handle} · {post.time}</div></div><span className="post-menu">•••</span></div><p className="post-body">{post.text}</p><div className="post-actions"><button className="post-action" onClick={() => toggleLike(i)} style={{color:liked.includes(i)?"#fb7185":undefined}}><Heart size={16} fill={liked.includes(i)?"currentColor":"none"}/> {post.likes + (liked.includes(i)?1:0)}</button><button className="post-action"><MessageSquare size={16}/> {post.comments}</button><button className="post-action"><Repeat2 size={16}/> {post.shares}</button><button className="post-action"><Gift size={16}/> إهداء</button><button className="post-action"><Bookmark size={16}/></button></div></article>)}
        </main> : <main className="tab-panel">
          {activeTab === "Chats" && <><section className="welcome"><div className="eyebrow">تواصل بدون حدود</div><h1>محادثات EMP Space</h1><p>مساحة واحدة لرسائلك الفردية ومجموعاتك.</p></section><section className="side-card tab-content"><div className="side-title">رسائلك الأخيرة</div>{["EMP Space · أهلًا بك في مجتمعك الجديد","Tech Hub · شفت آخر تحديث؟","ملاحظاتي · مساحة خاصة"].map((item,i)=><button className="tab-row" key={item} onClick={()=>setNotice("المحادثات الحقيقية ستعمل بعد ربط Realtime والتشفير")}><span className="avatar">{["E","T","Y"][i]}</span><span>{item}<small>{["رسالة ترحيب","منذ ساعة","مساحة شخصية"][i]}</small></span><span className="online-dot"/></button>)}</section><p className="demo-note">هذه معاينة واجهة فقط؛ لا توجد رسائل حقيقية أو تشفير مفعّل بعد.</p></>}
          {activeTab === "Channels" && <><section className="welcome"><div className="eyebrow">مجتمعات تهمك</div><h1>اكتشف القنوات</h1><p>تابع القنوات والمجتمعات التي تحبها.</p></section><section className="side-card tab-content">{["EMP News","Tech Hub","علوم وتقنية"].map((item,i)=><div className="tab-row" key={item}><span className="avatar">{["E","T","✦"][i]}</span><span>{item}<small>{["أخبار المنظومة والتحديثات","تقنية وبرمجة","مجتمع المعرفة"][i]}</small></span><button className="chip" onClick={()=>setNotice("المتابعة ستُحفظ بعد تفعيل الحسابات")}>متابعة</button></div>)}</section><p className="demo-note">قنوات تجريبية للعرض فقط.</p></>}
          {activeTab === "EMP AI" && <><section className="welcome"><div className="eyebrow">ذكاء داخل منظومة EMP</div><h1>EMP AI <Sparkles size={22} style={{display:"inline",verticalAlign:"middle"}}/></h1><p>مساعدك الذكي لتنظيم أفكارك واكتشاف محتوى مجتمعك.</p></section><section className="side-card tab-content"><div className="ai-message">أهلًا! أنا EMP AI. واجهتي جاهزة، وسيتم توصيل نموذج الذكاء الاصطناعي في مرحلة الخدمات.</div><div className="ai-input"><input placeholder="اكتب سؤالك..." /><button className="chip" onClick={()=>setNotice("EMP AI غير متصل حتى إعداد خدمة الذكاء الاصطناعي")}>إرسال <Send size={13}/></button></div></section><p className="demo-note">واجهة تجريبية — لا يوجد نموذج ذكاء اصطناعي متصل حاليًا.</p></>}
        </main>}
        <aside className="sidebar">
          <section className="side-card"><div className="side-title">حسابك في EMP Space</div><div className="profile-mini"><div className="avatar">Y</div><div><strong>Youssef Ali</strong><small>@youssef · حساب تجريبي</small></div></div><div className="wallet-row"><div className="wallet-pill">🍎 0 <span>Apples</span></div><div className="wallet-pill">🪙 0 <span>Tokens</span></div></div></section>
          <section className="side-card"><div className="side-title">اختصارات سريعة</div><div className="quick-link"><span className="quick-icon"><UserRound size={16}/></span> الملف الشخصي</div><div className="quick-link"><span className="quick-icon"><Radio size={16}/></span> إنشاء قناة</div><div className="quick-link"><span className="quick-icon"><Gem size={16}/></span> Vault & Collectibles</div><div className="quick-link"><span className="quick-icon"><Bot size={16}/></span> BotFather</div><div className="quick-link"><span className="quick-icon"><Settings size={16}/></span> الإعدادات والخصوصية</div></section>
          <section className="side-card"><div className="side-title">كبر مجتمعك</div><p className="eyebrow" style={{lineHeight:2}}>ادعُ أصدقاءك إلى EMP Space. مكافآت Premium هتكون متاحة بعد تفعيل نظام الدعوات.</p><button className="chip" style={{width:"100%"}}>دعوة الأصدقاء <Users size={13} style={{display:"inline",verticalAlign:"middle"}}/></button></section>
        </aside>
      </div>

      <nav className="bottom-nav">{nav.map(({id,label,icon:Icon}) => <button key={id} className={`nav-item ${activeTab===id?"active":""}`} onClick={() => setActiveTab(id)}><Icon size={20}/>{label}</button>)}</nav>
      {drawerOpen && <><div className="drawer-backdrop" onClick={() => setDrawerOpen(false)} /><aside className="drawer"><button className="icon-btn" style={{marginRight:"auto"}} onClick={() => setDrawerOpen(false)} aria-label="إغلاق"><X size={18}/></button><div className="drawer-cover"><div className="drawer-avatar">Y</div></div><div className="drawer-user"><strong>Youssef Ali <ShieldCheck size={13} className="verified" style={{display:"inline"}}/></strong><small>@youssef · حساب تجريبي</small><button className="chip" style={{marginTop:10}} onClick={() => navigator.clipboard?.writeText("@youssef")}><Copy size={12} style={{display:"inline",verticalAlign:"middle"}/> نسخ اسم المستخدم</button></div><div className="wallet-row"><div className="wallet-pill">🍎 0 <span>Apples</span></div><div className="wallet-pill">🪙 0 <span>Tokens</span></div></div><div className="drawer-divider"/>{[{icon:UserRound,label:"الملف الشخصي"},{icon:Users,label:"دعوة 100 مستخدم"},{icon:Radio,label:"إنشاء قناة"},{icon:Bot,label:"BotFather"},{icon:Gem,label:"Vault & Collectibles"},{icon:Wallet,label:"المحفظة"},{icon:ShieldCheck,label:"الأمان والخصوصية"},{icon:Settings,label:"الإعدادات"}].map(({icon:Icon,label})=><button className="drawer-link" key={label} onClick={()=>setDrawerOpen(false)}><Icon size={18}/>{label}</button>)}</aside></>}
    </div>
      {composerOpen && <div className="modal-backdrop" onClick={() => setComposerOpen(false)}><section className="composer-modal" onClick={(e) => e.stopPropagation()}><div className="modal-head"><strong><PenLine size={17}/> إنشاء منشور</strong><button className="icon-btn" onClick={() => setComposerOpen(false)} aria-label="إغلاق"><X size={17}/></button></div><textarea value={draft} onChange={(e) => setDraft(e.target.value)} maxLength={2000} placeholder="شارك فكرة أو لحظة مع مجتمعك..." autoFocus/><div className="modal-foot"><span>{draft.length}/2000</span><button className="primary-btn" disabled={!draft.trim()} onClick={publishPost}>نشر المنشور <Send size={15}/></button></div><p className="demo-note">المنشور يُحفظ محليًا على هذا الجهاز فقط حتى ربط قاعدة البيانات.</p></section></div>}
      {notice && <div className="toast" role="status">{notice}<button onClick={() => setNotice("")} aria-label="إغلاق"><X size={14}/></button></div>}
  );
}

/* 管理後台程式（獨立成檔，讓網頁可以用嚴格的內容安全政策 CSP） */
{
let logs=[];
$("#e-cat").innerHTML=CATS.map(c=>`<option>${esc(c)}</option>`).join("");
const pct=(a,b)=>b?Math.round(a/b*100):0;

async function loadAll(){
  await loadOverrides();
  const {data,error}=await sb.from("logs").select("*").order("created_at",{ascending:false}).limit(200);
  if(error){$("#me").textContent="讀取提問紀錄失敗："+error.message;logs=[]}else logs=data;
  render();
}
function render(){
  const all=kbAll(), L=logs;
  const done=L.filter(l=>l.found===true||l.found===false), found=done.filter(l=>l.found).length, up=L.filter(l=>l.fb==="up").length, dn=L.filter(l=>l.fb==="down").length;
  const gaps=L.filter(l=>(l.found===false||l.fb==="down")&&!l.resolved&&l.cat!=="無關");
  const off=L.filter(l=>l.cat==="無關").length;
  const stale=all.filter(k=>!k.checked||(Date.now()-new Date(k.checked+"T00:00:00").getTime())/864e5>STALE_DAYS).length;
  const added=all.filter(k=>k.edited).length;
  const st=[[all.length+" 筆",`知識條目（後台新增／修改 ${added} 筆）`,null],[L.length+" 則","學生提問總數",null],[pct(found,done.length)+"%","AI 找得到答案的比例",pct(found,done.length)],[pct(up,up+dn)+"%",`滿意度（👍 ${up}／👎 ${dn}）`,pct(up,up+dn)],[gaps.length+" 則","待補知識缺口",null],[off+" 則","與東華無關的提問（已婉拒）",null],[stale+" 筆",`超過 ${STALE_DAYS} 天未查核`,null]];
  $("#stats").innerHTML=st.map(([b,s,p])=>`<div class="stat"><b>${esc(b)}</b><span>${esc(s)}</span>${p===null?"":`<div class="bar"><i style="width:${p}%"></i></div>`}</div>`).join("");
  const cc=CATS.map(c=>[c,L.filter(l=>l.cat===c).length]).sort((a,b)=>b[1]-a[1]); const mx=Math.max(1,...cc.map(x=>x[1]));
  $("#cats").innerHTML=L.length?cc.map(([c,n])=>`<div class="row"><span>${esc(c)}</span><div class="tr"><i style="width:${n/mx*100}%"></i></div><em>${n} 則 (${pct(n,L.length)}%)</em></div>`).join(""):'<p class="empty">還沒有提問紀錄。到學生端問幾個問題就會出現。</p>';
  $("#gaps").innerHTML=gaps.length?gaps.slice(0,30).map(g=>`<div class="gapi"><p>${esc(g.q)}<br><small>${esc(g.who||"")} · ${esc(g.cat)} · ${g.found?"學生按了沒幫到":"知識庫找不到"} · ${esc(new Date(g.created_at).toLocaleString("zh-TW",{month:"numeric",day:"numeric",hour:"2-digit",minute:"2-digit"}))}</small></p><button type="button" class="pill" data-fill="${esc(g.id)}">補充知識</button><button type="button" class="pill" data-done="${esc(g.id)}">標記已處理</button></div>`).join(""):'<p class="empty">目前沒有待補的缺口 👍</p>';
  $("#kbcount").textContent=`共 ${all.length} 筆`;
  $("#kbt").innerHTML=all.map(k=>`<tr><td>${esc(k.cat)}</td><td>${esc(k.t)}${k.aen?"":' <small style="color:var(--mute)">缺英文</small>'}${k.edited?' <small style="color:var(--sun)">已修改</small>':""}<br><small class="msg">${esc((k.tags||[]).map(t=>"#"+t).join(" "))} · 查核 ${esc(k.checked||"—")}</small></td><td><button type="button" class="pill" data-ed="${esc(k.id)}">編輯</button> <button type="button" class="pill" data-del="${esc(k.id)}">刪除</button></td></tr>`).join("");
}
function fillForm(k,gapId,q){
  $("#e-id").value=k?k.id:"";$("#e-gap").value=gapId||"";$("#e-cat").value=k?k.cat:"其他";$("#e-t").value=k?k.t:(q||"");
  $("#e-en").value=k?k.en||"":"";$("#e-a").value=k?k.a:"";$("#e-aen").value=k?k.aen||"":"";$("#e-tags").value=k?(k.tags||["全體"]).join("、"):"全體";$("#e-src").value=k?k.src||"":"";
  $("#eftitle").textContent=k?"編輯知識":"新增知識";$("#ef").scrollIntoView({behavior:"smooth",block:"start"});$("#e-a").focus();
}
$("#e-cancel").onclick=()=>{fillForm(null);$("#e-msg").textContent=""};
$("#gaps").addEventListener("click",async e=>{
  const f=e.target.closest("[data-fill]"),d=e.target.closest("[data-done]");
  if(f){const g=logs.find(l=>l.id===f.dataset.fill);if(g)fillForm(null,g.id,g.q)}
  if(d){await sb.from("logs").update({resolved:true}).eq("id",d.dataset.done);loadAll()}
});
$("#kbt").addEventListener("click",async e=>{
  const ed=e.target.closest("[data-ed]"),dl=e.target.closest("[data-del]");
  if(ed)fillForm(kbAll().find(k=>k.id===ed.dataset.ed));
  if(dl){if(dl.dataset.sure!=="1"){dl.dataset.sure="1";dl.textContent="再按一次確認";return}
    const k=kbAll().find(x=>x.id===dl.dataset.del);
    const {error}=await sb.from("kb").upsert({id:k.id,cat:k.cat,t:k.t,a:k.a,deleted:true});
    $("#e-msg").textContent=error?"刪除失敗："+error.message:"已刪除";loadAll()}
});
$("#ef").addEventListener("submit",async e=>{
  e.preventDefault();
  const btn=$("#ef button.btn"); if(btn.disabled)return; btn.disabled=true; setTimeout(()=>btn.disabled=false,1500);
  const id=$("#e-id").value||"u"+Date.now().toString(36);
  const row={id,cat:$("#e-cat").value,t:$("#e-t").value.trim(),en:$("#e-en").value.trim(),a:$("#e-a").value.trim(),aen:$("#e-aen").value.trim(),
    src:safeUrl($("#e-src").value.trim()),tags:$("#e-tags").value.split(/[,，、\s]+/).filter(Boolean).slice(0,6),checked:today(),deleted:false};
  const {error}=await sb.from("kb").upsert(row);
  if(error){$("#e-msg").textContent="儲存失敗："+error.message;return}
  const g=$("#e-gap").value; if(g)await sb.from("logs").update({resolved:true}).eq("id",g);
  fillForm(null);$("#e-msg").textContent="已儲存，AI 下一次回答就會用到這筆知識。";loadAll();
});

/* 只有白名單（admins 資料表）裡的帳號能進後台 */
let idleTimer=null;
function resetIdle(){clearTimeout(idleTimer);idleTimer=setTimeout(()=>{sb.auth.signOut();$("#lmsg").textContent="閒置超過 30 分鐘，已自動登出。"},30*60*1000)}
["click","keydown","scroll"].forEach(ev=>addEventListener(ev,()=>{if(!$("#app").hidden)resetIdle()},{passive:true}));
async function showApp(session){
  $("#app").hidden=true;$("#login").hidden=!!session;
  if(!session){clearTimeout(idleTimer);return}
  const {data:ok,error}=await sb.rpc("is_admin");
  if(error||ok!==true){await sb.auth.signOut();$("#login").hidden=false;$("#lmsg").textContent="這個帳號沒有管理權限。";return}
  $("#app").hidden=false;$("#me").textContent="已登入："+session.user.email;resetIdle();loadAll();
}
if(!sb){$("#nocfg").hidden=false}
else{
  sb.auth.getSession().then(({data})=>showApp(data.session));
  sb.auth.onAuthStateChange((_e,s)=>showApp(s));
  let fails=0,lockUntil=0;
  $("#login").addEventListener("submit",async e=>{e.preventDefault();
    if(Date.now()<lockUntil){$("#lmsg").textContent="嘗試太多次，請 "+Math.ceil((lockUntil-Date.now())/1000)+" 秒後再試。";return}
    $("#lmsg").textContent="登入中…";
    const {error}=await sb.auth.signInWithPassword({email:$("#em").value.trim(),password:$("#pw").value});
    $("#pw").value="";
    if(error){fails++;if(fails>=5){lockUntil=Date.now()+60000*Math.min(fails-4,10)}$("#lmsg").textContent="帳號或密碼錯誤。"}
    else{fails=0;$("#lmsg").textContent=""}});
  $("#out").onclick=()=>sb.auth.signOut();
}
}

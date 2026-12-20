/* 學生端程式（獨立成檔，讓網頁可以用嚴格的內容安全政策 CSP） */
{
const CHIPS=["加退選和初選差在哪？","畢業要修幾學分？我是馬來西亞中五生","我可以打工嗎？一週幾小時？","How do I get from Hualien station to campus?","志學街有什麼素食？","生病要去哪裡看醫生？","大一僑生有什麼獎學金？"];
const AI_ON = !!sb;
if (AI_ON) { $("#mode").textContent = "AI 已連線 · Gemini 依東華知識庫回答"; $("#dot").classList.add("on"); }

/* ---------- 知識庫瀏覽 ---------- */
let cat="全部", term="";
function renderTabs(){const cs=["全部",...new Set(kbAll().map(k=>k.cat)),"中英詞彙庫"];$("#tabs").innerHTML=cs.map(c=>`<button type="button" class="pill${c===cat?" on":""}" data-c="${esc(c)}" aria-pressed="${c===cat}">${esc(c)}</button>`).join("")}
function renderKB(hl){
  const t=term.trim().toLowerCase();
  if(cat==="中英詞彙庫"){const g=GLOSS.filter(([a,b])=>!t||(a+b).toLowerCase().includes(t));$("#list").innerHTML=`<div class="gl">${g.map(([a,b])=>`<div>${esc(a)}</div><div>${esc(b)}</div>`).join("")}</div>`;$("#count").textContent=`統一詞彙 ${g.length} 組：AI 回答時用這些標準譯名`;return}
  const rows=kbAll().filter(k=>(cat==="全部"||k.cat===cat)&&(!t||(k.t+k.a+k.cat+k.en+(k.aen||"")+(k.tags||[]).join("")).toLowerCase().includes(t)));
  $("#list").innerHTML=rows.map(k=>{const h=hl&&hl.includes(k.id);const u=safeUrl(k.src);return`<details id="kb-${esc(k.id)}" class="${h?"hl":""}" ${h?"open":""}><summary><span>${esc(k.cat)}</span>${esc(k.t)}</summary>${k.en?`<div class="en">${esc(k.en)}</div>`:""}<p>${esc(k.a)}</p>${k.aen?`<details class="aen"><summary>English</summary><p>${esc(k.aen)}</p></details>`:""}<div class="tg">${(k.tags||[]).map(x=>`<i>#${esc(x)}</i>`).join("")}<small>資料查核：${esc(k.checked||"—")}</small></div>${u?`<a href="${esc(u)}" target="_blank" rel="noopener">資料來源 ↗</a>`:""}</details>`}).join("");
  $("#count").textContent=`共 ${rows.length} 筆／全部 ${kbAll().length} 筆`;
}
$("#tabs").addEventListener("click",e=>{const b=e.target.closest("button");if(!b)return;cat=b.dataset.c;renderTabs();renderKB()});
$("#s").addEventListener("input",e=>{term=e.target.value;renderKB()});
function showRef(id){cat="全部";term="";$("#s").value="";renderTabs();renderKB([id]);const el=document.getElementById("kb-"+id);if(el)el.scrollIntoView({behavior:"smooth",block:"nearest"})}

/* ---------- 聊天 ---------- */
const log=$("#log"); let history=[], busy=false, bi=false;
function userB(t){const d=document.createElement("div");d.className="m u";d.textContent=t;log.appendChild(d);log.scrollTop=log.scrollHeight}
function botB(t){const d=document.createElement("div");d.className="m b";const x=document.createElement("div");x.className="tx";x.textContent=t;d.appendChild(x);log.appendChild(d);log.scrollTop=log.scrollHeight;return d}
function greet(){log.innerHTML="";history=[];botB("嗨！我是僑伴 👋 東華僑生的生活夥伴。\n可以用中文、English、Bahasa 或其他語言問我選課、學分、居留證、健保、打工、交通和志學街美食。")}
greet(); $("#newc").onclick=greet;
$("#who").innerHTML=IDS.map(x=>`<option>${esc(x)}</option>`).join("");
$("#bi").onclick=()=>{bi=!bi;$("#bi").setAttribute("aria-pressed",bi);$("#bi").classList.toggle("on",bi)};
$("#chips").innerHTML=CHIPS.map(c=>`<button type="button" class="pill">${esc(c)}</button>`).join("");
$("#chips").addEventListener("click",e=>{const b=e.target.closest("button");if(b)ask(b.textContent)});

function speak(text){
  if(!("speechSynthesis" in window))return;
  speechSynthesis.cancel();
  const u=new SpeechSynthesisUtterance(text.slice(0,1500));
  u.lang=/[一-鿿]/.test(text)?"zh-TW":"en-US";speechSynthesis.speak(u);
}
async function feedback(logId,v){if(!sb||!logId)return;try{await sb.rpc("set_feedback",{log_id:logId,v})}catch(e){}}

function decorate(d,r,logId){
  const box=document.createElement("div");box.className="meta";
  if(r.found===false){d.classList.add("gap");const p=document.createElement("div");p.textContent="📝 你的問題已記錄，管理員會補充這部分資料。";box.appendChild(p)}
  const refs=(r.refs||[]).map(i=>kbAll().find(k=>k.id===i)).filter(Boolean);
  if(refs.length){const row=document.createElement("div");row.className="r";row.innerHTML='<span class="lb">資料來源：</span>';for(const k of refs){const b=document.createElement("button");b.type="button";b.className="pill";b.textContent="📎 "+k.t;b.onclick=()=>showRef(k.id);row.appendChild(b)}box.appendChild(row)}
  const fus=(r.followups||[]).filter(x=>typeof x==="string").slice(0,3);
  if(fus.length){const row=document.createElement("div");row.className="r";row.innerHTML='<span class="lb">你可能還想問：</span>';for(const f of fus){const b=document.createElement("button");b.type="button";b.className="pill fu";b.textContent=f;b.onclick=()=>ask(f);row.appendChild(b)}box.appendChild(row)}
  const row=document.createElement("div");row.className="r";row.innerHTML='<span class="lb">這則回答有幫助嗎？</span>';
  const up=document.createElement("button"),dn=document.createElement("button");up.type=dn.type="button";up.className=dn.className="pill";up.textContent="👍 有幫助";dn.textContent="👎 沒幫到";
  const fb=v=>{up.classList.toggle("on",v==="up");dn.classList.toggle("on",v==="down");feedback(logId,v)};
  up.onclick=()=>fb("up");dn.onclick=()=>fb("down");row.append(up,dn);
  const cp=document.createElement("button");cp.type="button";cp.className="pill";cp.textContent="複製";cp.onclick=async()=>{try{await navigator.clipboard.writeText(r.answer);cp.textContent="已複製"}catch(e){cp.textContent="無法複製"}};row.appendChild(cp);
  if("speechSynthesis" in window){const sp=document.createElement("button");sp.type="button";sp.className="pill";sp.textContent="🔊 朗讀";sp.onclick=()=>speak(r.answer);row.appendChild(sp)}
  box.appendChild(row);d.appendChild(box);
}

async function ask(q){
  q=(q||"").trim().slice(0,500); if(!q||busy)return; busy=true; $("#send").disabled=true;
  userB(q); const d=botB("思考中…"), tx=d.querySelector(".tx"); let r;
  if(AI_ON){
    try{
      const {data,error}=await sb.functions.invoke(CONFIG.FUNCTION_NAME,{body:{
        question:q, history:history.slice(-6), who:$("#who").value, bilingual:bi
      }});
      if(error){const st=error.context&&error.context.status;const e2=new Error("ai");e2.status=st;throw e2}
      if(!data||typeof data.answer!=="string"||!data.answer)throw new Error("empty");
      r=data;
    }catch(e){
      console.warn(e);r=localAnswer(q);r.logId=null;
      const body=r.answer.replace(/^（離線模式[^）]*）\n\n/,"").replace(/^\(Offline mode[^)]*\)\n\n/,"");
      r.answer=(e.status===429?"（問得太快了，請 1 分鐘後再試。先用關鍵字搜尋給你參考）":"（AI 連線失敗，改用關鍵字搜尋）")+"\n\n"+body;
    }
  }else r=localAnswer(q);
  if(!CATS.includes(r.cat))r.cat="其他";
  tx.textContent=r.answer;
  history.push({role:"user",content:q},{role:"assistant",content:r.answer});
  decorate(d,r,typeof r.logId==="string"?r.logId:null); if(r.refs&&r.refs.length)renderKB(r.refs);
  busy=false; $("#send").disabled=false; log.scrollTop=log.scrollHeight;
}
$("#f").addEventListener("submit",e=>{e.preventDefault();const v=$("#q").value;$("#q").value="";updCount();ask(v)});
function updCount(){const n=$("#q").value.length;$("#qc").textContent=n+" / 500";$("#qc").classList.toggle("warn",n>450)}
$("#q").addEventListener("input",updCount);updCount();
function pii(t){return /\b[A-Z]{1,2}\d{7,9}\b|\b\d{9,}\b/.test(t)}
$("#q").addEventListener("input",()=>{$("#piiw").hidden=!pii($("#q").value)});
$("#q").addEventListener("keydown",e=>{if(e.key==="Enter"&&!e.shiftKey&&!e.isComposing){e.preventDefault();$("#f").requestSubmit()}});

renderTabs(); renderKB();
loadOverrides().then(()=>{renderTabs();renderKB()});
}

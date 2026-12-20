-- =====================================================================
-- 東華僑伴：資安強化（只要在 Supabase → SQL Editor 執行一次）
-- 可以重複執行，不會壞掉
-- =====================================================================

-- 0. 確保雙語欄位存在
alter table public.kb add column if not exists aen text default '';

-- 1. 管理員白名單：只有名單上的帳號能改知識、看提問紀錄
create table if not exists public.admins (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz default now()
);
alter table public.admins enable row level security;
drop policy if exists "admins read self" on public.admins;
create policy "admins read self" on public.admins for select to authenticated using (user_id = auth.uid());
revoke all on public.admins from anon;
grant select on public.admins to authenticated;

-- 把目前所有已建立的帳號加入白名單（註冊已關閉，所以目前只有組長的帳號）
insert into public.admins (user_id) select id from auth.users on conflict do nothing;

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admins where user_id = auth.uid());
$$;
revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to anon, authenticated;

-- 2. 知識庫：所有人可讀；只有白名單管理員可寫；內容長度上限
drop policy if exists "kb write" on public.kb;
create policy "kb write" on public.kb for all to authenticated
  using (public.is_admin()) with check (public.is_admin());
do $$ begin
  alter table public.kb add constraint kb_len check (
    char_length(id) <= 40 and char_length(cat) <= 20 and char_length(t) <= 200
    and char_length(coalesce(en,'')) <= 200 and char_length(a) <= 4000
    and char_length(coalesce(aen,'')) <= 6000 and char_length(coalesce(src,'')) <= 500);
exception when duplicate_object then null; end $$;

-- 3. 提問紀錄：瀏覽器不能再直接寫入，改由 AI 程式（伺服器端）記錄並限流
alter table public.logs add column if not exists ip_hash text;
alter table public.logs alter column id set default gen_random_uuid();
create index if not exists logs_created on public.logs (created_at desc);
create index if not exists logs_ip_created on public.logs (ip_hash, created_at desc);

drop policy if exists "logs insert" on public.logs;
drop policy if exists "logs admin"  on public.logs;
drop policy if exists "logs admin read"   on public.logs;
drop policy if exists "logs admin update" on public.logs;
drop policy if exists "logs admin delete" on public.logs;
revoke insert, update, delete, select on public.logs from anon;
revoke insert on public.logs from authenticated;
create policy "logs admin read"   on public.logs for select to authenticated using (public.is_admin());
create policy "logs admin update" on public.logs for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "logs admin delete" on public.logs for delete to authenticated using (public.is_admin());

-- 4. 👍／👎：只能改 fb 一欄，而且只限 1 天內的提問
create or replace function public.set_feedback(log_id uuid, v text)
returns void language sql security definer set search_path = public as $$
  update public.logs set fb = v
  where id = log_id and v in ('up','down') and created_at > now() - interval '1 day';
$$;
revoke all on function public.set_feedback(uuid, text) from public;
grant execute on function public.set_feedback(uuid, text) to anon, authenticated;

-- 5. 把內建知識放進資料庫（AI 程式改從資料庫讀，不再相信瀏覽器傳來的內容）
--    已經在後台改過的同名知識不會被覆蓋
insert into public.kb (id,cat,t,en,a,aen,src,tags,checked,deleted) values
('c1','選課','選課的三個階段：初選 → 加退選 → 加簽','Course selection stages','東華選課分階段：①網路初選（依年級分段，結束後依各課設定的篩選方式排序，例如本系優先、大一優先、先上網優先等）；②網路加退選（只有「先上網選課優先」，先選先贏）；③人工加簽（課程額滿時，需授課老師同意）。之後還有停修。每學期的確切日期請看校務行事曆與教務處公告。','Course selection at NDHU has three stages: (1) Online pre-registration (initial selection), split by year; afterwards each course filters students by its own rules, such as own-department first, freshmen first, or first-come-first-served. (2) Online add/drop period: purely first-come-first-served. (3) Instructor permission to add (add slip) when a course is full. Course withdrawal comes after that. Check the academic calendar and Office of Academic Affairs notices for exact dates each semester.','https://aa.ndhu.edu.tw/var/file/4/1004/attach/24/pta_96621_5630598_27656.pdf',array['全體']::text[],'2026-12-15',false),
('c2','選課','一定要參加初選嗎？','Must I join pre-registration?','教務處建議務必參加初選：導師可以先給選課建議，老師也能依選課名單調整教學。初選篩選後沒選上的，可以在加退選時再搶。','The Office of Academic Affairs strongly recommends joining pre-registration: your mentor can advise you, and teachers can plan based on the list. If you are filtered out, you can still try again during the add/drop period.','https://aa.ndhu.edu.tw/var/file/4/1004/attach/24/pta_96621_5630598_27656.pdf',array['新生']::text[],'2026-12-15',false),
('c3','選課','初選時校核心（通識）課能選幾門？','Core-course limits in pre-registration','學士班初選時校核心課程有科目數上限：大一不限、大二 5 科、大三 4 科、大四以上 3 科（不含體育、軍訓、服務學習）。加退選不受此限制。此規定以教務處當學期公告為準。','During pre-registration, undergraduates can choose a limited number of university core (general education) courses: no limit for freshmen, 5 for sophomores, 4 for juniors, 3 for seniors and above (PE, military training and service learning not counted). The limit does not apply during add/drop. Follow each semester''s official notice.','https://aa.ndhu.edu.tw/var/file/4/1004/attach/24/pta_96621_5630598_27656.pdf',array['全體']::text[],'2026-12-15',false),
('c4','選課','大一的體育、中文能力與涵養要自己選嗎？','Are PE and Chinese auto-enrolled?','不用。大一新生的「體育(一)」「體育(二)」和「中文能力與涵養」由學校統一匯入課表。有的系在大一下才開中文課，所以上學期課表沒有是正常的。英語課洽語言中心（分機5492、5497），體育課洽體育中心（#6613），通識課洽通識中心（#6602、6603、6605）。','No. Freshmen are automatically enrolled in PE (1), PE (2) and Chinese Language Proficiency. Some departments offer the Chinese course in the second semester, so it is normal if it is missing in your first semester. Questions about English courses: Language Center (ext. 5492, 5497); PE: Physical Education Center (ext. 6613); general education: General Education Center (ext. 6602, 6603, 6605).','https://aa.ndhu.edu.tw/var/file/4/1004/attach/24/pta_96621_5630598_27656.pdf',array['新生']::text[],'2026-12-15',false),
('c5','選課','課程額滿怎麼加簽？','How to get instructor permission (add slip)','網路選課達到限修人數後才能加簽；需授課老師同意，再到教務處網頁下載「學生課程加簽粘貼單」，依系辦流程送出。建議加退選前先去旁聽想加的課。（以歷史系作業流程為例，各系細節可能不同，請問系辦。）','You can only ask for an add slip after a course reaches its enrollment limit online. Get the instructor''s approval, download the course add slip form from the Office of Academic Affairs website, and submit it following your department office''s process. Tip: sit in on the class before add/drop. (Based on the History Department''s procedure; ask your own department office for details.)','https://dhist.ndhu.edu.tw/var/file/60/1060/img/4182/318686084.doc',array['全體']::text[],'2026-12-15',false),
('c6','選課','選課消息去哪裡看？','Where are course notices posted?','選課資訊會寄到學校信箱，也可以到教務處網頁（aa.ndhu.edu.tw）的「公告事項」或校園公告系統（announce.ndhu.edu.tw）查詢。','Course selection news is sent to your school email. You can also check the announcements on the Office of Academic Affairs website (aa.ndhu.edu.tw) or the campus announcement system (announce.ndhu.edu.tw).','https://aa.ndhu.edu.tw/var/file/4/1004/attach/24/pta_96621_5630598_27656.pdf',array['全體']::text[],'2026-12-15',false),
('k1','學分','「學分」是什麼？怎麼算？','What is a credit?','在台灣，1 學分大約是每週上課 1 小時、上一整個學期（約 18 週）。所以一門 3 學分的課，通常每週上 3 小時。畢業要修滿系上規定的總學分，而且必修、選修、通識各類別都要達標，不是只看總數。','In Taiwan, 1 credit is roughly 1 hour of class per week for a full semester (about 18 weeks), so a 3-credit course usually meets 3 hours a week. To graduate you must reach your department''s total credits AND meet each category (required, elective, general education), not just the total.','https://aa.ndhu.edu.tw/var/file/4/1004/attach/85/pta_155402_1984165_78623.pdf',array['新生']::text[],'2026-12-15',false),
('k2','學分','畢業要幾學分？','Credits needed to graduate','東華多數學系學士班是 128 學分以上才能畢業（例如資工系、教育行政與管理學系），並且要滿足校核心課程和系上學程的規定。不同學程中相同的課可同時認列，但畢業學分只算一次。確切規定請看自己學系當屆的「課規」。','Most NDHU undergraduate programs require at least 128 credits (e.g., Computer Science, Educational Administration and Management), plus the university core courses and your department''s program requirements. A course can count toward different programs, but only once toward graduation credits. Check your department''s curriculum requirements for your entering year.','https://www.csie.ndhu.edu.tw/?p=21518',array['全體']::text[],'2026-12-15',false),
('k3','學分','海外中五生畢業學分要多修？','Extra credits for Form 5 (中五) students','有些學系規定：持海外中五生學制（例如香港舊制、部分馬來西亞獨中/國中中五畢業）入學的學生，畢業學分至少要多修 12 學分，總共至少 140 學分。資工系課規就有這條。請到自己學系課規確認是否適用。','Some departments require students admitted with an overseas Form 5 (secondary) qualification, such as the old Hong Kong system or some Malaysian Form 5 graduates, to take at least 12 extra credits, i.e. at least 140 credits in total. The Computer Science curriculum has this rule. Check whether your department''s curriculum requirements apply to you.','https://www.csie.ndhu.edu.tw/?p=21518',array['中五生','港澳生']::text[],'2026-12-15',false),
('k4','學分','每學期最多能修幾學分？','Max credits per semester','每學期最高、最低學分依各學系規定。以資工系為例：除體育、軍訓外每學期上限 24 學分，成績在全班前 25% 可增加到 27 學分。','Maximum and minimum credits per semester are set by each department. Example (Computer Science): up to 24 credits per semester excluding PE and military training; students in the top 25% of their class may take up to 27.','https://www.csie.ndhu.edu.tw/?p=21518',array['全體']::text[],'2026-12-15',false),
('k5','學分','英文畢業門檻','English graduation requirement','學士班除了修校核心英語必修 6 學分，還要通過語言中心規定的英語能力檢測並登錄成績，才達到英語畢業標準。符合條件可申請英語免修，通過後給 6 學分。','Besides 6 required credits of university core English, undergraduates must pass an English proficiency test recognized by the Language Center and register the score to meet the English graduation requirement. Eligible students can apply for an English course exemption and receive 6 credits.','https://www.csie.ndhu.edu.tw/?p=21518',array['全體']::text[],'2026-12-15',false),
('d1','證件保險','居留證要多久內辦？','Resident certificate deadline','持中華民國護照或入境許可證入境、在台沒有戶籍者：入境 15 天內到移民署花蓮服務站辦臺灣地區居留證（有戶籍者則 30 天內到戶政事務所遷入）。港澳生到移民署線上系統申辦。線上系統：coa.immigration.gov.tw。','If you entered with an ROC passport or entry permit and have no household registration in Taiwan, apply for a Taiwan Resident Certificate at the National Immigration Agency Hualien Service Center within 15 days of arrival (with household registration: register at the household registration office within 30 days). Hong Kong and Macau students apply through the NIA online system: coa.immigration.gov.tw.','https://exam.ndhu.edu.tw/var/file/104/1104/attach/7/pta_136973_6203232_38609.pdf',array['新生','僑生','港澳生']::text[],'2026-12-15',false),
('d2','證件保險','健保什麼時候可以加入？','When can I join NHI?','僑生拿到居留證後，在台連續居住滿 6 個月（或期間只出境一次且不超過 30 天，扣掉出境天數累計滿 6 個月）就要以學校為投保單位加入全民健保。','After you get your Resident Certificate, you must join National Health Insurance (NHI) through the university once you have lived in Taiwan continuously for 6 months (or left only once for no more than 30 days, with 6 months counted excluding the days away).','https://www.nhi.gov.tw/ch/dl-72718-2f56651c5a814b4cae4b8176333914e7-1.pdf',array['僑生','港澳生']::text[],'2026-12-15',false),
('d3','證件保險','還沒有健保前怎麼辦？費用多少？','Insurance before NHI and its cost','還不符合健保資格的新生必須參加學校的醫療保險，每學期開學註冊時收 3,000 元。已符合健保資格的，每學期註冊時收 6 個月健保費 4,956 元，國際事務處協助轉入。','New students not yet eligible for NHI must join the university''s medical insurance: NT$3,000 per semester, charged at registration. Eligible students pay NHI for 6 months (NT$4,956) at registration each semester; the Office of International Affairs helps transfer you in.','https://exam.ndhu.edu.tw/var/file/104/1104/attach/7/pta_136973_6203232_38609.pdf',array['新生','僑生','港澳生']::text[],'2026-12-15',false),
('d4','證件保險','可以打工嗎？','Can I work part-time?','可以，但一定要先向勞動部申請工作許可。學期中每週最多 20 小時，寒暑假不受 20 小時限制。工作許可最長 1 年，到期要重新申請。沒有許可就打工會被罰，情節重大可能被遣返且 3 年內不能入境。','Yes, but you must first apply for a work permit from the Ministry of Labor. During the semester you may work up to 20 hours per week; there is no 20-hour limit during winter and summer breaks. A work permit lasts up to 1 year and must be renewed. Working without a permit leads to fines, and serious cases can mean deportation and a 3-year entry ban.','https://www.ocac.gov.tw/OCAC/Pages/List.aspx?nodeid=4490',array['僑生','港澳生']::text[],'2026-12-15',false),
('d5','證件保險','清寒僑生助學金','Need-based grant for overseas students','二年級以上、前一學年成績平均及格、沒有申誡以上處分的僑生可申請，每人每月 3,000 元（研究生不適用）。已領其他政府學雜費補助者不能重複申請。依國際事務處每年公告辦理。','Overseas Chinese students in their 2nd year or above, with a passing average in the previous year and no disciplinary record of a demerit warning or above, can apply. The grant is NT$3,000 per month (not for graduate students). You cannot combine it with other government tuition subsidies. Follow the Office of International Affairs'' yearly notice.','https://oia.ndhu.edu.tw/?p=16337',array['僑生']::text[],'2026-12-15',false),
('h1','找誰幫忙','國際事務處（僑生窗口）','Office of International Affairs contact','國際事務處在行政大樓 6 樓。僑生、港澳生業務可洽魏小姐 03-8905119；也可寄信 issa@gms.ndhu.edu.tw。新生開學當天要到國際事務處報到。','The Office of International Affairs (OIA) is on the 6th floor of the Administration Building. For overseas Chinese and Hong Kong/Macau student matters, contact Ms. Wei at 03-8905119 or email issa@gms.ndhu.edu.tw. New students must check in at the OIA on the first day of school.','https://exam.ndhu.edu.tw/var/file/104/1104/attach/7/pta_136973_6203232_38609.pdf',array['僑生','港澳生']::text[],'2026-12-15',false),
('h2','找誰幫忙','生病了去哪？','Where to see a doctor','健康中心在行政大樓一樓 114 室，週一到週五 8:00–17:00，特定時段有醫師看診。到學校特約醫院看病記得帶健保卡和學生證，掛號費有優惠。','The Health Center is in Room 114, 1st floor of the Administration Building, open Monday-Friday 8:00-17:00, with doctors at set times. When visiting the university''s partner hospitals, bring your NHI card and student ID for a registration fee discount.','https://faculty.ndhu.edu.tw/~ndhu_iso/health.htm',array['全體']::text[],'2026-12-15',false),
('h3','找誰幫忙','新生註冊系統帳密','Registration system login','網路註冊系統 sys.ndhu.edu.tw/AA/REG/register/，帳號是學號，預設密碼是「學號+0」。戶籍地址填原居住國家的地址。','Online registration system: sys.ndhu.edu.tw/AA/REG/register/. Your username is your student ID; the default password is your student ID followed by 0. Use your home-country address as your permanent address.','https://oia.ndhu.edu.tw/var/file/27/1027/img/4764/632112259.pdf',array['新生']::text[],'2026-12-15',false),
('h4','找誰幫忙','寒暑假可以住宿舍嗎？','Summer dorm housing','暑假有開放暑期住宿，需在每年 5 月左右上網申請（sys.ndhu.edu.tw/sa/summer/login.aspx），由生輔組統一安排房間。例如 2025 年暑宿期間是 6/23 到 8/25。費用與開放宿舍每年公告不同。','Summer housing is available. Apply online around May each year (sys.ndhu.edu.tw/sa/summer/login.aspx); the Student Life Section assigns rooms. For example, summer 2025 housing ran from June 23 to August 25. Fees and open dorms change each year.','https://osa.ndhu.edu.tw/p/406-1005-239713,r356.php?Lang=zh-tw',array['全體']::text[],'2026-12-15',false),
('t1','交通','花蓮火車站怎麼到東華？','Hualien Station to campus','①太魯閣客運 301：花蓮轉運站發車，約 40–50 分鐘，校內停圖書館、育成中心、原住民學院、行政大樓，可刷一卡通/悠遊卡；②統聯（花蓮客運）1121 往光復，校內停行政大樓、育成中心、圖書館；③計程車約 20–30 分鐘，約 400–500 元，學生證搭特約計程車有優惠。','(1) Taroko Bus 301 from Hualien Transfer Station, about 40-50 minutes, stopping on campus at the Library, Incubation Center, College of Indigenous Studies and Administration Building; iPASS/EasyCard accepted. (2) Ubus (Hualien Bus) 1121 towards Guangfu, stopping at the Administration Building, Incubation Center and Library. (3) Taxi: about 20-30 minutes, around NT$400-500; partner taxis give a discount with your student ID.','https://ga.ndhu.edu.tw/p/16-1006-150910.php?Lang=en',array['新生']::text[],'2026-12-15',false),
('t2','交通','志學火車站離學校多遠？','How far is Zhixue Station?','志學站離東華後門（志學門）約 750 公尺、離前門約 2 公里。只有部分班次停志學站，大部分人坐到花蓮站再轉車。台北到花蓮搭普悠瑪/太魯閣號約 2–2.5 小時。','Zhixue Station is about 750 m from NDHU''s back gate (Zhixue Gate) and about 2 km from the main gate. Only some trains stop there, so most people ride to Hualien Station and transfer. Taipei to Hualien takes about 2-2.5 hours by Puyuma or Taroko Express.','https://osa.ndhu.edu.tw/var/file/5/1005/attach/52/pta_140236_6076851_50017.pdf',array['新生']::text[],'2026-12-15',false),
('t3','交通','連假回宿舍有公車嗎？','Holiday buses to the dorms','1121 在兩天以上連假的前一天和收假當天，最後三班會繞進宿舍區。','On the day before a holiday of 2+ days and on the last day of the holiday, the last three 1121 buses detour into the dorm area.','https://ndhufreshman.ndhu.edu.tw/var/file/159/1159/img/162649715.pdf',array['全體']::text[],'2026-12-15',false),
('t4','交通','特約計程車電話','Partner taxi numbers','中美計程車 03-8234432；名星汽車行 0800-432-432；國風汽車行 0800-097-097；仟合 0800-353-600。','Partner taxis: Zhongmei Taxi 03-8234432; Mingxing 0800-432-432; Guofeng 0800-097-097; Qianhe 0800-353-600.','https://faculty.ndhu.edu.tw/~artsusr/2024arts/2024%E7%A0%94%E8%A8%8E%E6%9C%83%E4%BA%A4%E9%80%9A%E4%BD%8F%E5%AE%BF%E8%B3%87%E8%A8%8A.pdf',array['全體']::text[],'2026-12-15',false),
('f1','志學街','志學街在哪？','Where is Zhixue Street?','「志學街」是學生對志學村中正路一帶的叫法，就在東華後門（志學門）外，是學校附近餐廳和商店最集中的地方。很多學生會用 LINE 帳號「NDHU menu」查菜單。','"Zhixue Street" is what students call the Zhongzheng Road area of Zhixue Village, right outside NDHU''s back gate (Zhixue Gate). It has the most restaurants and shops near campus. Many students check menus with the LINE account "NDHU menu".','https://www.dcard.tw/f/ndhu/p/239732612',array['新生']::text[],'2026-12-15',false),
('f2','志學街','早餐 / 早午餐推薦','Breakfast & brunch picks','盛夏果實早午餐（中正路95號，09:00–16:00，奶茶可續）；zero距離早午餐（招牌超長「大阪燒狂蛋餅」）；熊屋（有賣飯）；麥樂多（6:00 就開，有素食）；呼朋（薯條、翡翠抓餅）；麥味登套餐划算。','Breakfast and brunch picks: Shengxia Guoshi Brunch (盛夏果實, 95 Zhongzheng Rd, 09:00-16:00, free milk tea refills); Zero Distance Brunch (zero距離, famous for its extra-long okonomiyaki-style egg pancake); Xiong Wu (熊屋, also serves rice); Mai Le Duo (麥樂多, opens at 6:00, vegetarian options); Hu Peng (呼朋, fries and scallion pancakes); MWD (麥味登) set meals are good value.','https://travel.yam.com/article/119164',array['全體']::text[],'2026-12-15',false),
('f3','志學街','100 元內吃飽的正餐','Meals under NT$100','學生常推：蘭州拉麵（一餐約 100 元）、樂和（炸豬排飯約 80 元）、心饗食城招牌飯、好佳和極鮮坊炒飯、宜親木盒便當、李桑爌肉飯（每天例湯不同）、老師傅乾麵。想吃到飽可以去呼呼鍋或韓屋。價格會變動。','Meals under about NT$100: Lanzhou Ramen (蘭州拉麵, about NT$100), Le He (樂和, fried pork cutlet rice about NT$80), Xinxiang (心饗食城), fried rice at Haojia (好佳) and Jixianfang (極鮮坊), Yiqin bento (宜親木盒便當), Li Sang braised pork rice (李桑爌肉飯, daily soup), Lao Shifu dry noodles (老師傅乾麵). For all-you-can-eat: Huhu Hot Pot (呼呼鍋) or Han Wu (韓屋). Prices change.','https://www.dcard.tw/f/ndhu/p/239732612',array['全體']::text[],'2026-12-15',false),
('f4','志學街','素食','Vegetarian options','有素食選擇的店：吮八芳、好佳、朱緣、八方、賀田屋、麥樂多。','Shops with vegetarian options: Shun Ba Fang (吮八芳), Haojia (好佳), Zhu Yuan (朱緣), Ba Fang (八方), Hetian Wu (賀田屋), Mai Le Duo (麥樂多).','https://www.dcard.tw/f/ndhu/p/239732612',array['全體']::text[],'2026-12-15',false),
('f5','志學街','宵夜、手搖飲、餐車','Late-night food, drinks, food trucks','宵夜有很多滷味（涵築、林記興、惠阿姨）、東山鴨頭、鹽水雞、雞排、串燒。手搖飲學生說啵比最便宜，老莊、叮哥珍奶評價高。下午後門外空地常有餐車：蔥抓餅、章魚燒、車輪餅、大腸包小腸等。','Late-night food: lots of lu wei (braised snacks: 涵築, 林記興, 惠阿姨), Dongshan duck heads, salty chicken, fried chicken cutlets and skewers. Drinks: students say Bobi (啵比) is cheapest; Lao Zhuang (老莊) and Ding Ge (叮哥) bubble tea are well rated. In the afternoon food trucks often park outside the back gate: scallion pancakes, takoyaki, wheel cakes, sausage-in-sausage and more.','https://www.dcard.tw/f/ndhu/p/239732612',array['全體']::text[],'2026-12-15',false),
('f6','學長姐經驗','店家會不會倒？','Do shops close often?','志學的店家變動很快，例如吖樣已經歇業。去之前建議先看 Google 地圖或店家粉專的最新營業時間。','Shops in Zhixue change often; for example, Ya Yang (吖樣) has closed. Check Google Maps or the shop''s page for current opening hours before you go.','https://www.dcard.tw/f/ndhu/p/239800296',array['全體']::text[],'2026-12-15',false),
('h5','找誰幫忙','境外生住宿舍有優先嗎？','Dorm priority for international students','有。學校宿舍床位優先分配的對象包含「具當學年住宿資格之境外生」和境外碩博新生，另外大一新生、大一升大二生也優先。申請期間和方式依生輔組每學期公告。','Yes. Dorm beds are prioritized for international/overseas students eligible for housing that year and new overseas master''s/PhD students, as well as freshmen and students going from first to second year. Follow the Student Life Section''s notice each semester for how and when to apply.','https://osa.ndhu.edu.tw/var/file/5/1005/attach/84/pta_107751_5220335_68825.pdf',array['新生','僑生','港澳生']::text[],'2026-12-15',false),
('x1','學長姐經驗','初選沒選上怎麼辦？','Didn''t get a course in pre-registration?','學長姐經驗：先別慌。初選是篩選制，加退選才是「先上網先選上」，所以加退選一開放就上線搶；想加的課先去旁聽，確定要修再加簽。初選前也可以先找導師諮詢。','From senior students: don''t panic. Pre-registration uses filtering; add/drop is first-come-first-served, so get online the moment add/drop opens. Sit in on the course you want first, then ask for an add slip if you decide to take it. You can also talk to your mentor before pre-registration.','https://aa.ndhu.edu.tw/var/file/4/1004/attach/24/pta_96621_5630598_27656.pdf',array['全體']::text[],'2026-12-15',false),
('x2','學長姐經驗','剛到志學不知道吃什麼','New here and don''t know where to eat','學長姐經驗：很多新生剛開學一直吃便利商店。可以先加 LINE 的「NDHU menu」看各店菜單，或看 Dcard 東華版的志學美食整理文，每年都有人更新愛店清單和票選。','From senior students: many freshmen end up eating at convenience stores all the time. Add the LINE account "NDHU menu" to see shop menus, or read the Zhixue food guides on the NDHU board of Dcard, which are updated every year.','https://www.dcard.tw/f/ndhu/p/239732612',array['新生']::text[],'2026-12-15',false),
('b1','證件保險','要怎麼開銀行或郵局帳戶？','How do I open a bank or post office account?','先拿到居留證再去開戶比較順利。
• 要帶：居留證正本＋第二證件（通常是護照），學生再帶學生證
• 居留證剩不到 3 個月，有些銀行不給開戶
• 未滿 18 歲：要帶經中華民國駐外館處驗證的家長「法定代理人同意書」，或在台監護人簽署的同意書
• 各家銀行、郵局規定不同，出發前先打電話問
• 開戶通常要半天，建議找台灣同學陪同','Things go smoother if you get your Resident Certificate first.
• Bring: your Resident Certificate (original) plus a second ID (usually your passport); students also bring a student ID
• Some banks refuse to open an account if your residence permit has less than 3 months left
• Under 18: bring a parental (legal guardian) consent form verified by an ROC overseas mission, or one signed by your guardian in Taiwan
• Rules differ between banks and post offices, so call first
• Opening an account usually takes half a day; ask a Taiwanese classmate to come with you','https://www.taishinbank.com.tw/TSB/personal/common/important-notice/TSBankImportantNotice-001191/',array['新生','僑生','港澳生']::text[],'2026-12-15',false),
('m1','找誰幫忙','附近有哪些診所和醫院？','Clinics and hospitals near campus','小病先去校內健康中心；嚴重或緊急直接去醫院，緊急狀況打 119。看病帶健保卡、居留證、學生證。
壽豐（學校附近）：信德診所（家醫科、耳鼻喉科）03-866-1197，可講英文；壽豐鄉衛生所 03-865-2101；門諾醫院壽豐分院 03-866-4600。
花蓮市：門諾醫院 03-824-1234（可講英文）；花蓮慈濟醫院 03-856-1825（可講英文，費用較高）；衛福部花蓮醫院 03-835-8141。
藥局店員多半只講中文，可用 Google 翻譯。','For minor illness, go to the campus Health Center; for serious illness or emergencies, go straight to a hospital and call 119 in an emergency. Bring your NHI card, Resident Certificate and student ID.
Shoufeng (near campus): Xinde Clinic (family medicine, ENT) 03-866-1197, English OK; Shoufeng Township Health Station 03-865-2101; Mennonite Hospital Shoufeng Branch 03-866-4600.
Hualien City: Mennonite Christian Hospital 03-824-1234 (English OK); Hualien Tzu Chi Hospital 03-856-1825 (English OK, more expensive); MOHW Hualien Hospital 03-835-8141.
Pharmacy staff mostly speak only Chinese; Google Translate helps.','https://sites.google.com/csie.ndhu.edu.tw/csiesurvivalguide/medical-and-health-services',array['全體']::text[],'2026-12-15',false),
('r1','找誰幫忙','想在校外租房子要注意什麼？','Renting off campus: what should I know?','學校建議優先住宿舍（便宜、近、消防設備完整）。真的要外宿：
• 找房：學校首頁 → 在校生 → 在校學生生活資訊 → 校外租屋資訊查詢（輸入學號與選課密碼），或教育部雲端租屋服務平台
• 常見地區：志學門（後門）附近，或大門附近、吳全、平和
• 看房：結伴去、不同時段看，確認熱水器在室外通風處、有偵煙器
• 簽約：水電、網路、管理費怎麼算要寫進合約，多頁合約蓋騎縫章
• 租屋糾紛：帶合約到學務處生活輔導組求助','The university recommends living in the dorms (cheap, close, full fire safety). If you rent off campus:
• Find a place: NDHU homepage → Current Students → Student Life Information → Off-campus Housing (log in with student ID and course selection password), or the Ministry of Education''s cloud rental platform
• Common areas: near Zhixue Gate (back gate), the main gate, Wuquan and Pinghe
• Viewing: go with a friend, visit at different times, check the water heater is outdoors with ventilation and there is a smoke detector
• Contract: write down how electricity, water, internet and management fees are charged; stamp across page joins on multi-page contracts
• Disputes: bring your contract to the Student Life Section of the Office of Student Affairs','https://announce.ndhu.edu.tw/message_6/1680138265/112.03.29%E6%A0%A1%E5%A4%96%E7%A7%9F%E5%B1%8B%E6%B3%A8%E6%84%8F%E4%BA%8B%E9%A0%85.pdf',array['全體']::text[],'2026-12-15',false)
on conflict (id) do nothing;

-- 伺服器端（Edge Function）用的 service_role 也要明確授權，新專案不會自動給
grant usage on schema public to service_role;
grant select, insert, update, delete on public.kb, public.logs, public.admins to service_role;

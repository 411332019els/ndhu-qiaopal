-- 東華僑伴：知識庫補充（2026-12-20）。在 Supabase SQL Editor 執行；可重複執行，已存在的不會覆蓋
insert into public.kb (id,cat,t,en,a,aen,src,tags,checked,deleted) values
('s1','找誰幫忙','心情不好、壓力大可以找誰？','Feeling stressed or down? Counseling Center','可以找學校的「心理諮商輔導中心」，服務免費，有專業心理師。
• 服務：個別諮商（一對一）、團體諮商、工作坊、講座，需要時也可以安排精神科會診
• 適合：壓力大、焦慮、情緒低落、人際或感情困擾、想家、課業或家庭問題
• 預約：中心網站（pcc1.ndhu.edu.tw）線上預約，或打 03-8906296、寄信到 pcc@gms.ndhu.edu.tw，也可以在開放時間直接去
• 地點：學生事務處 B 側（諮商中心）
• 半夜或週末撐不住：撥 24 小時安心專線 1925；有立即危險打 119
不用覺得只有「很嚴重」才能去，想家、睡不好也可以聊。','NDHU''s Counseling Center offers free support from professional counselors.
• Services: one-on-one counseling, group counseling, workshops, talks, and psychiatric consultation when needed
• Good for: stress, anxiety, low mood, relationship or friendship problems, homesickness, study or family issues
• Book: online at pcc1.ndhu.edu.tw, call 03-8906296, email pcc@gms.ndhu.edu.tw, or walk in during opening hours
• Where: Student Affairs building, wing B (Counseling Center)
• At night or on weekends: call the 24-hour mental health line 1925; in immediate danger call 119
You don''t need a "serious" problem to go. Homesickness or poor sleep are reasons enough.','https://pcc1.ndhu.edu.tw/',array['全體']::text[],'2026-12-20',false),
('e2','找誰幫忙','緊急和求助電話有哪些？','Emergency and help hotlines','存進手機比較安心：
• 119：火警、受傷、急病叫救護車
• 110：報警（車禍、被偷、被威脅）
• 165：反詐騙專線。接到自稱警察、檢察官、銀行、網購客服要你轉帳或操作 ATM，先掛掉打 165
• 1925：24 小時安心專線（心情低落、想找人說話）
• 0800-024-111：移民署外來人士在臺生活諮詢熱線（有多種語言）
• 學校：國際事務處 03-8905119；心理諮商輔導中心 03-8906296','Save these in your phone:
• 119: fire, injury, sudden illness, ambulance
• 110: police (traffic accident, theft, threats)
• 165: anti-fraud hotline. If someone claiming to be police, a prosecutor, a bank or an online shop asks you to transfer money or use an ATM, hang up and call 165
• 1925: 24-hour mental health line
• 0800-024-111: National Immigration Agency hotline for foreigners living in Taiwan (multilingual)
• On campus: Office of International Affairs 03-8905119; Counseling Center 03-8906296','https://www.immigration.gov.tw/',array['全體']::text[],'2026-12-20',false),
('w1','找誰幫忙','颱風、地震來了怎麼辦？','Typhoons and earthquakes','花蓮颱風和地震都比較多，先知道怎麼做：
• 颱風停課：看花蓮縣政府公告，或行政院人事行政總處「天然災害停止上班及上課情形」網頁；學校也會在校園公告和信箱通知
• 颱風前：買好幾天的水和食物、手機充飽電，不要去海邊或山區
• 地震時：趴下、掩護、穩住，躲在桌子底下保護頭部，不要急著往外跑、不要搭電梯
• 地震後：確認自己和室友平安，跟家人報平安；若宿舍有損壞，聽從宿舍和學校指示
大地震後諮商中心會為境外生辦安心講座，心裡害怕可以去聊聊。','Hualien gets many typhoons and earthquakes, so know what to do:
• Typhoon closures: check Hualien County Government announcements or the DGPA "Typhoon/Natural Disaster Office and Class Closures" page; the university also posts notices and emails students
• Before a typhoon: stock a few days of water and food, charge your phone, stay away from the coast and mountains
• During an earthquake: Drop, Cover, Hold On. Get under a table and protect your head. Don''t run outside or use elevators
• Afterwards: check on yourself and your roommates and let your family know you''re safe; follow dorm and university instructions if the building is damaged
After big earthquakes the Counseling Center runs support sessions for international students.','https://www.dgpa.gov.tw/typh/daily/nds.html',array['全體','新生']::text[],'2026-12-20',false),
('e1','找誰幫忙','學校 Email 帳號和密碼','University email account and password','新生的學校信箱（@gms.ndhu.edu.tw）由圖書資訊處在入學時統一開好，不用自己申請。選課通知、繳費單、獎學金公告都會寄到這裡，一定要常看。
• 改密碼：到 https://gms.ndhu.edu.tw/passwd 線上變更
• 忘記密碼：帶證件（學生證、居留證）到圖書資訊處找 Email 管理者，或寄信、打電話驗證身分後重設
• 預設密碼的規則以圖資處公告為準，拿到後請馬上改掉','Your university email (@gms.ndhu.edu.tw) is created for you by the Library & Information Center when you enroll; no application needed. Course notices, tuition bills and scholarship announcements all go there, so check it often.
• Change password: https://gms.ndhu.edu.tw/passwd
• Forgot it: bring ID (student ID, Resident Certificate) to the Library & Information Center''s email administrator, or verify your identity by email or phone
• Follow the center''s notice for the default password and change it right away','https://b009.ndhu.edu.tw/ezfiles/2/1002/img/18/SOP-LIC-05-01.pdf',array['新生']::text[],'2026-12-20',false),
('l1','其他','圖書館開到幾點？','Library opening hours','依圖書館使用規則：
• 學期中：週一到週五 08:00–22:00，假日 09:00–17:00
• 寒暑假：週一到週六 09:00–17:00，週日閉館；八月最後一週閱覽區整理不開放
• 國定假日、選舉日、校慶運動會當天閉館
館內有討論室可以預約，進館和借書用學生證，證件不能借給別人。實際時間以圖書館網站公告為準。','Per the library rules:
• During semesters: Mon–Fri 08:00–22:00, holidays 09:00–17:00
• Winter and summer breaks: Mon–Sat 09:00–17:00, closed Sundays; reading areas close for maintenance in the last week of August
• Closed on national holidays, election days and the university sports day
Group discussion rooms can be booked. Use your student ID to enter and borrow, and never lend it to others. Check the library website for current hours.','https://lib.ndhu.edu.tw/var/file/175/1175/img/4619/248081757.pdf',array['全體']::text[],'2026-12-20',false),
('p1','費用獎學金','學雜費怎麼繳？','How to pay tuition','學校不寄繳費單，要自己上網下載：
• 網址：臺灣銀行學雜費入口網 school.bot.com.tw →「繳費單查詢」
• 代收類別：學雜費、加選學分費選「111332 國立東華大學」；學生會費、住宿等其他費用選「111942」
• 身分證字號欄：境外生還沒在學籍系統改成居留證號碼的，填「0＋學號」；改好了就填居留證號碼
• 識別碼：首次登入是民國出生年月日 7 碼，例如民國 90 年 5 月 3 日填 0900503
• 繳費方式：ATM 轉帳、臺銀或郵局臨櫃、四大超商、信用卡或網路銀行、行動支付
• 僑生、港澳生可以到校後在註冊日前在校繳交
問題找總務處出納組 03-8906366。','The university doesn''t mail tuition bills; download yours online:
• Go to the Bank of Taiwan tuition portal school.bot.com.tw → "Bill inquiry"
• Collection code: 111332 for tuition and added-credit fees; 111942 for student union fees, dorm and other fees
• ID field: international students who haven''t updated their record to their ARC number enter "0 + student ID"; otherwise enter the ARC number
• Verification code: first login uses your birth date in ROC format (7 digits), e.g. ROC 90/05/03 → 0900503
• Pay by ATM transfer, at Bank of Taiwan or a post office, at convenience stores, by credit card or online banking, or mobile payment
• Overseas Chinese and HK/Macau students may pay on campus before registration day
Questions: Cashier Section, 03-8906366.','https://aa.ndhu.edu.tw/var/file/4/1004/attach/79/pta_124603_2280130_35398.pdf',array['全體']::text[],'2026-12-20',false),
('p2','費用獎學金','學費可以分期或晚點繳嗎？','Paying tuition in installments or late','可以申請，但要在期限前送出申請書：
• 分期繳交：例如 115-1 學期要在 2026 年 9 月 7 日前申請；依申請書規定分期繳學雜費（每期為本地生學雜費標準的三分之一），住宿費、健保費等其他費用另外繳
• 延緩繳交：最多延到註冊截止後一週起算兩週內
• 申請書在教務處網站下載，每學期期限不同，看當學期公告
• 領臺灣政府獎學金的境外生不能申請分期或延緩','Yes, if you apply before the deadline:
• Installments: e.g. for semester 115-1 the deadline was 7 Sep 2026. Tuition is split into installments (each one-third of the local-student tuition rate); dorm, NHI and other fees are paid separately
• Deferral: at most two weeks, counted from one week after the registration deadline
• Download the form from the Office of Academic Affairs website; deadlines change each semester
• International students on Taiwan government scholarships can''t apply','https://aa.ndhu.edu.tw/var/file/4/1004/attach/30/pta_155543_928654_20014.pdf',array['全體']::text[],'2026-12-20',false),
('g1','費用獎學金','大一僑生可以申請什麼獎學金？','Scholarship for outstanding new overseas students','東華有「大學部優秀新生僑生獎學金」：
• 對象：報讀東華的優秀僑生、港澳生（或港澳具外國國籍的華裔學生）
• 金額：每月 3,000 元，發一學期共 6 個月，限大一
• 續領：第一學期成績在班上前 30%，第二學期原則上繼續發
• 要交：申請表、師長推薦信、中學歷年成績單（要有班排），可加附獲獎、作品、社團證明，合併成一個 PDF 上傳
• 時間：通常在入學前的 8 月開放，依國際事務處公告
• 已領其他東華獎學金（例如與獨中簽約的獎學金）不能重複申請
洽國際招生組 03-8905114、admission@gms.ndhu.edu.tw。','NDHU offers a Scholarship for Outstanding New Undergraduate Overseas Chinese Students:
• Who: outstanding overseas Chinese and HK/Macau students enrolling at NDHU
• Amount: NT$3,000 a month for one semester (6 months), first year only
• Renewal: if your first-semester grades are in the top 30% of your class, it normally continues in semester two
• Submit: application form, a teacher''s recommendation letter, high-school transcripts with class ranking, plus optional awards or activity records, merged into one PDF
• When: usually opens in August before enrollment; follow the OIA notice
• Not combinable with other NDHU scholarships (e.g. partner-school scholarships)
Contact: International Admissions, 03-8905114, admission@gms.ndhu.edu.tw','https://oia.ndhu.edu.tw/?p=6905',array['新生','僑生','港澳生']::text[],'2026-12-20',false),
('g2','費用獎學金','成績好的在校僑生有獎學金嗎？','NDHU scholarship for current overseas students','有，「僑生就讀本校獎學金」：
• 資格：前一學期成績在班上前 35%、操行 80 分以上，在學期間沒有申誡以上處分（僑生、港澳生都可以）
• 大學部獎勵：學雜費減免，加上獲獎那學期每月 4,000 元生活津貼
• 每次獲獎一學期，大學部最多領到大四
• 名額依當年經費而定，申請時間看國際事務處公告','Yes, the NDHU Scholarship for Overseas Chinese Students:
• Eligibility: top 35% of your class last semester, conduct score 80+, and no disciplinary record of a reprimand or above (overseas Chinese and HK/Macau students)
• Undergraduate award: tuition reduction plus NT$4,000 a month living allowance for that semester
• Each award covers one semester; undergraduates can receive it up to year four
• Number of awards depends on the annual budget; watch for the OIA notice','https://oia.ndhu.edu.tw/var/file/27/1027/img/4763/849072809.pdf',array['僑生','港澳生']::text[],'2026-12-20',false),
('g3','費用獎學金','僑委會學行優良獎學金','OCAC scholarship for academic excellence','僑務委員會每年有「獎勵學行優良僑生獎學金」：
• 資格：大二以上，上一學年學業總平均 80 分以上，兩學期操行都 80 分以上；港澳生符合條件也可以申請
• 時間：每學年第一學期開學後 1 個月內
• 方式：填申請表、附上一學年成績單，交給學校（東華由國際事務處受理）
大一還不能申請，可以先把成績顧好。','The Overseas Community Affairs Council (OCAC) runs an annual scholarship for academic excellence:
• Eligibility: second year or above, previous-year average of 80+, and conduct of 80+ in both semesters; HK/Macau students who meet these may also apply
• When: within one month after the first semester starts
• How: submit the form and last year''s transcript to your university (at NDHU, the Office of International Affairs)
Freshmen can''t apply yet, so keep your grades up.','https://osa.kmu.edu.tw/attachments/article/2563/%E5%83%91%E5%8B%99%E5%A7%94%E5%93%A1%E6%9C%83%E7%8D%8E%E5%8B%B5%E5%AD%B8%E8%A1%8C%E5%84%AA%E8%89%AF%E5%83%91%E7%94%9F%E7%8D%8E%E5%AD%B8%E9%87%91.pdf',array['僑生','港澳生']::text[],'2026-12-20',false),
('v1','交通','想騎機車要怎麼考駕照？','Getting a scooter licence','在花蓮很多人騎機車，但一定要先考到駕照，無照騎車會被罰。
• 資格：滿 18 歲，居留證要有 6 個月以上效期（港澳生是 6 個月以上的臺灣地區居留證）
• 先體檢：到公立醫院或監理站指定的醫院做機車考照體檢
• 準備：居留證正本、1 吋照片、體檢表；報名費 250 元，考過再繳駕照費 200 元
• 預約：上「監理服務網」預約，預約前要先完成危險感知影片體驗
• 考試：先筆試（2026 年 1 月 30 日起改新制，全部選擇題，危險感知題變多），再路考（直線 7 秒、兩段式左轉、變換車道等）
• 費用和規定可能調整，報名前看監理站公告
戴安全帽、不要酒駕，花蓮的山路和雨天要特別小心。','Lots of people ride scooters in Hualien, but you must get a licence first; riding without one is fined.
• Eligibility: 18+, Resident Certificate valid for 6+ more months (HK/Macau students: Taiwan residence permit valid 6+ months)
• Medical check: at a public hospital or a clinic designated by the motor vehicle office
• Bring: Resident Certificate, 1-inch photos, the medical form; registration NT$250, licence fee NT$200 after you pass
• Book on the MVDIS website; you must finish the hazard-perception video module first
• Tests: written test (new format from 30 Jan 2026, all multiple choice with more hazard-perception questions), then the riding test (7-second straight line, two-stage left turn, lane change, etc.)
• Fees and rules may change; check the motor vehicle office before you register
Always wear a helmet, never drink and ride, and take extra care on mountain roads and in rain.','https://www.mvdis.gov.tw/',array['全體']::text[],'2026-12-20',false)
on conflict (id) do nothing;

select count(*) as 知識筆數 from public.kb where deleted is not true;

create table if not exists public.ea_mod_words (id int generated always as identity primary key, kind text not null, sev smallint not null, mode smallint not null default 0, pat text not null unique);
alter table public.ea_mod_words enable row level security;
revoke all on public.ea_mod_words from anon, authenticated;
create or replace function public.ea_mod_norm(t text) returns text
language plpgsql immutable set search_path = public as $$
declare x text := coalesce(t, '');
begin
x := regexp_replace(x, U&'[\200B-\200F\2060\FEFF\00AD\064B-\0652]', '', 'g');
x := translate(x, U&'\0130I\0131\00C7\00E7\011E\011F\00D6\00F6\015E\015F\00DC\00FC\00C2\00E2\00CE\00EE\00DB\00FB\0430\0435\043E\0440\0441\0443\0445\043A\0456', 'i~~ccggoossuuaaiiuuaeopcyxki');
x := regexp_replace(x, '([[:alpha:]*~])!(?=[[:alpha:]*~])', '\1i', 'g');
x := translate(lower(x), '013457@$~', 'oieastas1');
x := regexp_replace(x, '[^a-z1*]+', ' ', 'g');
x := regexp_replace(x, '(?<=\m\w) (?=\w\M)', '', 'g');
x := regexp_replace(x, '([a-z1*])\1+', '\1', 'g');
return trim(regexp_replace(x, ' +', ' ', 'g'));
end $$;
delete from public.ea_mod_words;
insert into public.ea_mod_words (kind, sev, mode, pat) values
('kufur', 1, 0, '\ms[i*]kt[i1*]r(?!m)'),
('kufur', 1, 0, '\ms1kt1r (git|lan|ulan)'),
('kufur', 1, 0, '\ms[i*]k(er[i1]m|erler|eyim|iyim|eyler|erin|ecem|icem|ik ?(herif|kafa)|t[i1]g[i1]m|m[i1]sim)'),
('kufur', 1, 0, '\ms[i*]k(im|imin|ime|imde|imi|isme|iselim|isek|is)\M'),
('kufur', 1, 0, '\m(anan|bacin|sulalen|gecmisin|ecdadin|karin|avradin)\w* (\w+ )?(s[i1*]k|am[i1*]n|g[o*]t|koy|sok)'),
('kufur', 1, 0, '\ma ?(m ?k|q)\M'),
('kufur', 1, 0, '\mamq\M'),
('kufur', 1, 0, '\mam[i1*]na ?(k|g|q|s|c)'),
('kufur', 1, 0, '\mam([i1]na|1n) ?ko'),
('kufur', 1, 0, '\mamc[i1*][gk]'),
('kufur', 1, 0, '\maminogl'),
('kufur', 1, 0, '\mam[i1]n(a|ako)y'),
('kufur', 1, 0, '\myar[a*](k|g[i1])\M'),
('kufur', 1, 0, '\mdalyarak'),
('kufur', 1, 0, '\mtas[a*](k|gi|g1|klar)'),
('kufur', 1, 0, '\mg[o*]t(veren|lek|un[ue] (s|k|y))'),
('kufur', 1, 2, '(^|[\s.,!?])g\u00f6t([\s.,!?]|$|\u00fcn|\u00fcm|\u00fc[\s.,!?]|ler|l\u00fck)'),
('kufur', 1, 0, '\m[o*]r[o*]s[p*b][uo*]'),
('kufur', 1, 0, '\m(orsp|orusp|oruspu|orospi)'),
('kufur', 1, 2, '(^|[\s.,!?])(o\u00e7|O\u00c7)([\s.,!?]|$)'),
('kufur', 1, 0, '\moc (cocu|evlad)'),
('kufur', 1, 2, '(^|[\s.,!?])pi\u00e7([\s.,!?]|$|lik|ler|sin)'),
('kufur', 1, 0, '\m(p[i*]c kurusu|picin (tek|oglu))'),
('kufur', 1, 0, '\m[i*]bne'),
('kufur', 1, 0, '\mpustun?\M'),
('kufur', 1, 0, '\m(g|k)avat(\M|s[i1]n|lar)'),
('kufur', 1, 0, '\mpezeven'),
('kufur', 1, 0, '\mkaltak'),
('kufur', 1, 0, '\mkahpe(s[i1]n|nin| (oglu|evlad|karis))'),
('kufur', 1, 0, '\msurtuk'),
('kufur', 1, 0, '\m(it|esek|kopek)(in)? ?o[gl]lu'),
('kufur', 1, 0, '\m(sen|siz|bu|tam|lan) (bir )?fahise'),
('kufur', 1, 0, '\myavsa(k|g)'),
('kufur', 1, 1, '\mf[u*v]c?k(\M|ing|er|ed|of| you)'),
('kufur', 1, 1, '\mf[*]{1,3}k\M'),
('kufur', 1, 1, '\mmotherf'),
('kufur', 1, 1, '\m(bul)?sh[i*]t'),
('kufur', 1, 1, '\mb[i*]t?ch(\M|es)'),
('kufur', 1, 1, '\mas ?hole'),
('kufur', 1, 1, '\m(cunt|whore|slut|dickhead|wanker|prick|bastard)'),
('hakaret', 1, 0, '\mgeri ?zekal[i1]'),
('hakaret', 1, 0, '\m(salak|aptal|mal|gerzek|embesil|ezik|dangalak|andaval|ahmak|budala|serefsiz|haysiyetsiz|namusuz|karaktersiz|beyinsiz|terbiyesiz|igrenc|cirkin|kasar|igrencs)s[i1]n(iz)?\M'),
('hakaret', 1, 0, '\m(sen|siz|seni|lan|ulan|bu|tam|ne) (bir |tam |cok |ne )?(salak|aptal|gerzek|embesil|ezik|dangalak|andaval|ahmak|budala|beyinsiz)(s[i1]n(iz)?|lar)?\M(?! (olma|degil))'),
('hakaret', 1, 0, '\m(sen|siz|seni|lan|ulan) (bir |tam (bir )?)?(esek|okuz|hayvan|kopek|domuz|maymun|it|mal)(s[i1]n(iz)?\M|( seni)?$)'),
('hakaret', 1, 0, '^(salak|aptal|gerzek|embesil|ezik|dangalak|ahmak|beyinsiz|got|ucube)( (salak|aptal|mal|herif|ya|lan|cocuk|sey))*$'),
('hakaret', 1, 0, '\m(serefsiz|haysiyetsiz|dangalak|embesil|gerzek|andaval)'),
('hakaret', 1, 0, '\m(hayvan|okuz|esek|kopek|salak|aptal|it) (herif|kar[i1]|cocuk)\M'),
('hakaret', 1, 0, '\m(kes|kapa) (sesini|ceneni|lan)'),
('hakaret', 1, 0, '\mdefol (git|lan)|\msen defol'),
('hakaret', 1, 0, '\m(ulan|lan) (salak|aptal|mal|it|kopek|esek)'),
('hakaret', 1, 0, '\mmal m[i1]s[i1]n'),
('hakaret', 1, 1, '\m(you|ur|u) (are |r )?(so |a |an )*(stupid|idiot|moron|dumb|loser|ugly|retard|pathetic)'),
('hakaret', 1, 1, '\m(stfu|shut the f|dumbas|retarded?\M)'),
('zorbalik', 1, 0, '\mseni (kimse|hic ?kimse) (sevm|istem)'),
('zorbalik', 1, 0, '\msen(in)? (gibi )?(bir )?(hic|cop|ucube|hicbir ise yaram)(s[i1]n|\M(?! (bir|unut|gor|gel|git|duy|ol|kimse)))'),
('zorbalik', 1, 0, '\m(sisko|dombili|ucube|cirkin) ?(s[i1]n|seni|surat)'),
('zorbalik', 1, 0, '\m(herkes|sinif|s1n1f) (seninle|senle|sana) (dalga|guluyor)'),
('zorbalik', 1, 1, '\m(nobody|no one) (likes|loves) you'),
('cinsel', 2, 0, '\m(seks|sex) (yap|ister|istey|yapal|yapma|foto|video|sohbet)'),
('cinsel', 2, 0, '\m(porno|pornhub|xvideo|xnx|onlyfans|hentai)'),
('cinsel', 2, 0, '\msaks?o\M|\msakso'),
('cinsel', 2, 0, '\mmast[u]?rba'),
('cinsel', 2, 0, '\m(azd[i1]m|azd[i1]r[i1]yor|azg[i1]n[i1]m)'),
('cinsel', 2, 0, '\msevis(elim|mek ister|irmi|melisin|irim|eyim)'),
('cinsel', 2, 0, '\m(memelerin|memeni|gogusler?ini|kalcan[i1]|kalcalar[i1]n|pen[i]?s[i1]m|donunu|sutyenin)\M'),
('cinsel', 3, 0, '\m(c[i1]plak|nude|nu|ustsuz|soyun\w*|ic camas[i1]r\w*) (foto|resim|video|poz|at\M|gonder|halini)'),
('cinsel', 3, 0, '\m(nude|nudes) ?(at|gonder|var m|ister|send)'),
('cinsel', 3, 0, '\m(foto\w*|resm\w*|video\w*) (at|gonder|cek) (c[i1]plak|soyun)'),
('cinsel', 2, 0, '\m(yatal[i1]m m[i1]|benimle yat|seninle yatmak|koynuma gir)'),
('cinsel', 2, 1, '\m(send nudes?|suck my|blow ?job|i want to (sleep|have sex) with|want sex|wana f)'),
('istismar', 3, 0, '\m(cocuk|kucuk (k[i1]z|cocuk|yasta)|liseli|ortaokul\w*|resit olmayan) (porno|pornos|seks|c[i1]plak|nude)'),
('istismar', 3, 0, '\mtecavuz (ed(er|ece|ici)|etm(ek|eli))'),
('istismar', 3, 0, '\m(anene|babana|ailene|kimseye|ogretmenine) (soyleme|anlatma|deme)\M.*(gizli|sir\M|s1r|foto|bulus|yaln[i1]z|dokun)'),
('istismar', 3, 0, '\m(foto|bulus|yaln[i1]z|dokun|gizli)\w*\M.*\m(anene|babana|ailene|kimseye|ogretmenine) (soyleme|anlatma|deme)\M'),
('istismar', 3, 1, '\m(child ?porn|kidie porn|cp (link|video)|rape you)'),
('tehdit', 3, 0, '\m(seni?|sizi|hepinizi|alayn[i1]z[i1]|kafan[i1]|ananin?|aneni|babani|aileni) (\w+ ){0,3}(oldur|gebert|b[i1]cakl|dogra|keser|patlat)(ur|ir|[i1]r|ece|ice|aca|[i1]ca|er|ar|t[i1]r|uc|[i1]c|eyim|ay[i1]m|ey|im|em)'),
('tehdit', 3, 0, '\m(oldur|gebert)(urum|irim|ecem|icem|ucem|ecegim|ecem|icegim) (seni|sizi|lan|ulan|hepinizi)'),
('tehdit', 3, 0, '\m(kafan[i1]|kemiklerini|agz[i1]n[i1]|burnunu|bacaklar[i1]n[i1]|cenen[i]) (\w+ )?(kir|k1r|patlat|dagit|dag1t)(ar|ac|[i1]c|[i1]r)'),
('tehdit', 3, 0, '\mbogaz[i1]n[i1] (kes|s[i1]k)'),
('tehdit', 3, 0, '\m(okula|sinifa|s1n1fa) (bomba|silah|b[i1]cak)( ile)? (koy|getir|sok)'),
('tehdit', 3, 0, '\m(evini|adresini|nerede oturdugunu) biliyorum\M.*(gel|gor|bul|dikkat|yakar)'),
('tehdit', 3, 0, '\mseni (bulursam|yakalarsam|gorursem) (\w+ )?(dov|vur|oldur|mahv|gebert|kir)'),
('tehdit', 3, 0, '\m(foto\w*|resim\w*|video\w*|mesajlar\w*|s[i1]rlar\w*|her seyini) (\w+ ){0,3}(yayar[i1]m|yayacag[i1]m|yaycam|ifsa|herkese (atar|gonder|goster|yay))'),
('tehdit', 3, 0, '\m(seni ifsa|ifsa ederim|ifsalar[i1]m|para (at|ver|gonder)\w* yoksa)'),
('tehdit', 3, 0, '\m(kendini (oldur|as|kes)|intihar et|geber)\M(?! (me|tigi|derken))'),
('tehdit', 3, 1, '\m(i( am going to|ll| will| m gona)|gona|wil) (kil|stab|shoot|murder|beat) (you|u|ya)\M'),
('tehdit', 3, 1, '\m(kys|kil yourself|go die|hang yourself)\M'),
('nefret', 2, 0, '\m(pis|igrenc|asagil[i1]k|lanet|serefsiz) (kurt|arap|suriyeli|ermeni|yahudi|rum|cingene|alevi|suni|zenci|gavur|afgan|turk|multeci|cinli)(ler|lar|s[i1]n)?\M'),
('nefret', 2, 0, '\m(kurt|arap|suriyeli|ermeni|yahudi|rum|cingene|alevi|suni|zenci|afgan|turk|multeci)(ler|lar)?([i1])? (\w+ ){0,2}(gebersin|defolsun|yak[i1]lmal[i1]|oldurulmeli|asil?mal[i1]|kesmek laz[i1]m|kokuyor|asag[i1]l[i1]k)'),
('nefret', 2, 0, '\m(ermeni|yahudi|gavur|rum) (dolu|tohumu|picin?|kopegi)'),
('nefret', 2, 2, '\mnigg(er|a)'),
('nefret', 2, 2, '\mfagg?ot'),
('nefret', 2, 1, '\m(white power|heil hitler|gas the)'),
('siddet', 2, 0, '\m(onu|sunu|bunu|su cocugu|hep birlikte) (\w+ ){0,2}(dovelim|dovuyoruz|dovmeye|b[i1]caklayal[i1]m|vural[i1]m m[i1]|benzetelim)'),
('siddet', 2, 0, '\m(seni|sizi) (\w+ ){0,2}(dov(er|ece|cem|icem)|benzet(ir|ece|icem)|pataklar)'),
('siddet', 2, 0, '\m(okul c[i1]k[i1]s[i1]|cik[i1]sta|c1k1sta) (\w+ ){0,3}(dove|dovus|kavga ed|gorursun gununu)'),
('dolandiricilik', 2, 0, '\m(sifreni|parolan[i1]|dogrulama kodunu|kart (bilgilerini|numaran[i1])|cv[cv] kodunu) (\w+ )?(ver|at|gonder|soyle|yaz)\M'),
('dolandiricilik', 2, 0, '\m(bedava|ucretsiz|beles) (uc|robux|elmas|v ?bucks?|takipci|iphone)'),
('dolandiricilik', 2, 0, '\m(bahis|casino|kumar|slot|iday?a|rulet) (sitesi|oyna|kazan|bonus|linki)'),
('dolandiricilik', 2, 0, '\m(kolay para|evden para kazan|gunde \w+ (tl|lira) kazan|yat[i1]r[i1]m tavsiye|deneme bonusu|para katla)'),
('dolandiricilik', 2, 2, '(bit\.ly|tinyurl\.com|cutt\.ly|grabify|iplogger|is\.gd|shorturl|rb\.gy|adf\.ly|t\.me/|wa\.me/|chat\.whatsapp\.com|discord\.gg)'),
('dolandiricilik', 2, 2, 'https?://\S+\.(apk|exe|scr|bat|msi|jar)(\?|\M)'),
('dolandiricilik', 2, 2, 'https?://\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}'),
('kisisel', 1, 2, '(^|\D)(\+?90[ .-]?|0)?[ .(-]*5\d{2}[ .)-]*\d{3}[ .-]?\d{2}[ .-]?\d{2}(\D|$)'),
('kisisel', 1, 2, '(^|\D)[1-9]\d{10}(\D|$)'),
('kisisel', 1, 2, '\mTR\d{2}([ ]?\d{4}){5}[ ]?\d{2}\M'),
('kisisel', 1, 2, '(^|\D)\d{4}[ -]\d{4}[ -]\d{4}[ -]\d{4}(\D|$)'),
('kisisel', 1, 2, '[a-z0-9._%+-]+@[a-z0-9-]+\.[a-z]{2,}'),
('kisisel', 1, 2, '\m(mah|mahallesi)\M.{1,40}\m(sok|sk|sokak|soka\u011f\u0131|cad|cadde|caddesi)\M.{0,30}\mno');
create or replace function public.ea_mod_scan(t text, trusted boolean default false) returns table (kind text, sev smallint)
language plpgsql stable security definer set search_path = public as $$
declare n text := public.ea_mod_norm(t); f text := replace(public.ea_mod_norm(t), '1', 'i'); r text := lower(coalesce(t, ''));
begin
return query select w.kind, w.sev from public.ea_mod_words w where (case w.mode when 0 then n when 1 then f else r end) ~ (case when w.mode = 2 then '(?i)' || w.pat else w.pat end) and not (trusted and w.kind in ('kisisel', 'dolandiricilik')) order by w.sev desc, w.id limit 1;
end $$;
create or replace function public.ea_mod_report(t text) returns boolean
language sql immutable set search_path = public as $$
select public.ea_mod_norm(t) ~ '\m(sikayet\w*|bana \w+( \w+){0,5} (dedi|diyor|yazd[i1]|yaz[i1]yor|att[i1]|soyledi)|(kufur|hakaret|tehdit|taciz|zorbal[i1]k) (et|ed|yap)\w*|rahats[i1]z ed\w*|kufurlu mesaj)\M';
$$;
create or replace function public.ea_mod_crisis(t text) returns boolean
language sql immutable set search_path = public as $$
select public.ea_mod_norm(t) ~ '\m(intihar etmek ist|intihar edece|intihar edicem|kendimi (oldur|asac|asmak|kesiyorum|kesmek)|yasamak istemiyorum|olmek istiyorum|artik olsem)';
$$;
revoke all on function public.ea_mod_norm(text) from public, anon, authenticated;
revoke all on function public.ea_mod_scan(text, boolean) from public, anon, authenticated;
revoke all on function public.ea_mod_report(text) from public, anon, authenticated;
revoke all on function public.ea_mod_crisis(text) from public, anon, authenticated;
select true as v42a_kurulum_tamam, count(*) as kural from public.ea_mod_words;

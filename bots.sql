-- Bots de Pépites : toujours affichés « 🤖 bot », jamais de note en étoiles.
-- Pour tout retirer : arrêter la tâche « bots-pepites », puis retirer les comptes en @bots.pepites.invalid
create extension if not exists pg_cron;
create table if not exists private.bots(id uuid primary key references auth.users(id) on delete cascade, lang text not null, artists text[] not null, moods text[] not null);
alter table private.bots enable row level security;
revoke all on private.bots from public, anon, authenticated;

create temp table b(i int, nom text, lang text, service text, artists text[], moods text[]) on commit drop;
insert into b values
(1,'Ama','fr','apple','{Ayra Starr,Tems,Tyla}','{🕺 Pour danser,🌙 Pour la nuit}'),
(2,'Kévin','fr','spotify','{Damso,Ninho,SDM}','{🔥 Ça tue,💪 Ça motive}'),
(3,'Fifamè','fr','apple','{Angélique Kidjo,Aya Nakamura,Josey}','{🫶 Amoureux,🕺 Pour danser}'),
(4,'Yanis','fr','apple','{SZA,Frank Ocean,Daniel Caesar}','{🌙 Pour la nuit,☁️ Chill}'),
(5,'Grace','en','youtube','{Sinach,CeCe Winans,Nathaniel Bassey}','{🙏 Ça apaise}'),
(6,'Moussa','fr','youtube','{Youssou N''Dour,Salif Keita,Oumou Sangaré}','{📼 Nostalgie,🙏 Ça apaise}'),
(7,'Chidi','en','spotify','{Burna Boy,Asake,Wizkid}','{🔥 Ça tue,🕺 Pour danser}'),
(8,'Léa','fr','spotify','{Stromae,Angèle,Zaho de Sagazan}','{🌧️ Mélancolique,☁️ Chill}'),
(9,'Junior','fr','youtube','{Fally Ipupa,Koffi Olomide,Ferre Gola}','{🕺 Pour danser,🫶 Amoureux}'),
(10,'Nadia','en','apple','{Powfu,Laufey,Billie Eilish}','{🌧️ Mélancolique,🌙 Pour la nuit}'),
(11,'Koffi','fr','apple','{Didi B,Himra,Suspect 95}','{🔥 Ça tue,💪 Ça motive}'),
(12,'Zainab','en','apple','{Simi,Johnny Drille,Adekunle Gold}','{🫶 Amoureux,☁️ Chill}'),
(13,'Thabo','en','spotify','{Kabza De Small,DJ Maphorisa,Uncle Waffles}','{🕺 Pour danser}'),
(14,'Inès','fr','spotify','{Tiakola,Franglish,Dadju}','{🫶 Amoureux,🌙 Pour la nuit}'),
(15,'Malik','en','spotify','{Kendrick Lamar,J. Cole,Nas}','{💪 Ça motive,📼 Nostalgie}'),
(16,'Sofia','en','spotify','{Bad Bunny,KAROL G,ROSALÍA}','{🕺 Pour danser,🔥 Ça tue}'),
(17,'Rachid','fr','youtube','{Khaled,Soolking,Cheb Mami}','{📼 Nostalgie,🕺 Pour danser}'),
(18,'Emma','en','apple','{Taylor Swift,Olivia Rodrigo,Gracie Abrams}','{🌧️ Mélancolique,🫶 Amoureux}'),
(19,'Blaise','fr','youtube','{Magic System,DJ Arafat,Serge Beynaud}','{🕺 Pour danser,📼 Nostalgie}'),
(20,'Akosua','en','apple','{Black Sherif,Amaarae,King Promise}','{🌙 Pour la nuit,🔥 Ça tue}'),
(21,'Hugo','fr','spotify','{Daft Punk,Justice,Polo & Pan}','{🕺 Pour danser,☁️ Chill}'),
(22,'Mariam','fr','apple','{Fatoumata Diawara,Rokia Traoré,Ali Farka Touré}','{🙏 Ça apaise,☁️ Chill}'),
(23,'Dave','en','spotify','{Arctic Monkeys,Tame Impala,Radiohead}','{🌙 Pour la nuit,🌧️ Mélancolique}'),
(24,'Prisca','fr','apple','{Ronisia,Imen Es,Wejdene}','{🫶 Amoureux,🕺 Pour danser}'),
(25,'Samuel','en','youtube','{Bob Marley,Chronixx,Protoje}','{☁️ Chill,🙏 Ça apaise}'),
(26,'Yuki','en','spotify','{Nujabes,Joe Hisaishi,Fujii Kaze}','{☁️ Chill,📼 Nostalgie}'),
(27,'Olivia','en','spotify','{Miles Davis,Nina Simone,Norah Jones}','{🌙 Pour la nuit,🙏 Ça apaise}'),
(28,'Cédric','fr','apple','{Booba,Kaaris,Gazo}','{💪 Ça motive,🔥 Ça tue}'),
(29,'Aïcha','fr','apple','{Beyoncé,Rihanna,Alicia Keys}','{💪 Ça motive,🫶 Amoureux}'),
(30,'Tunde','en','apple','{Fela Kuti,Lagbaja,Seun Kuti}','{📼 Nostalgie,🔥 Ça tue}');
insert into auth.users(id, instance_id, aud, role, email, email_confirmed_at, created_at, updated_at, raw_app_meta_data, raw_user_meta_data, confirmation_token, recovery_token, email_change_token_new, email_change)
select ('b0700000-0000-4000-a000-' || lpad(i::text,12,'0'))::uuid, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'bot' || i || '@bots.pepites.invalid', now(), now(), now(), '{}', '{}', '', '', '', '' from b on conflict do nothing;
insert into public.profiles(id, username, service) select ('b0700000-0000-4000-a000-' || lpad(i::text,12,'0'))::uuid, nom || ' 🤖 bot', service from b on conflict do nothing;
insert into private.bots select ('b0700000-0000-4000-a000-' || lpad(i::text,12,'0'))::uuid, lang, artists, moods from b on conflict (id) do update set artists = excluded.artists, moods = excluded.moods;

create or replace function private.bot_post(p_bot uuid, p_at timestamptz default now()) returns text language plpgsql security definer set search_path = '' as $f$
declare b private.bots; a text; r extensions.http_response; s jsonb; t text;
  fr text[] := array['Celui-là, je ne m’en lasse pas.','Premier son de ma journée.','À mettre à fond dans la voiture.','Vous le connaissiez, celui-là ?','Je le remets encore une fois.','Dites-moi ce que vous en pensez.','Casque obligatoire.','Impossible de rester assis.'];
  en text[] := array['Can’t get tired of this one.','First song of my day.','Play it loud in the car.','Did you know this one?','On repeat again.','Tell me what you think.','Headphones on for this.','This one deserves more love.'];
begin
  select * into b from private.bots where id = p_bot;
  a := b.artists[1 + floor(random() * array_length(b.artists, 1))::int];
  perform extensions.http_set_curlopt('CURLOPT_TIMEOUT_MS', '5000');
  r := extensions.http_get(('https://itunes.apple.com/search?media=music&entity=song&attribute=artistTerm&country=fr&limit=15&term=' || extensions.urlencode(a::varchar))::varchar);
  if r.status <> 200 then return 'apple ' || r.status; end if;
  select x into s from jsonb_array_elements(r.content::jsonb -> 'results') x
    where x->>'kind' = 'song' and x->>'artistName' ilike '%' || a || '%' and x->>'trackViewUrl' like 'https://music.apple.com/%'
      and not exists(select 1 from public.posts p where p.user_id = p_bot and p.song_id = x->>'trackId') order by random() limit 1;
  if s is null then return 'rien pour ' || a; end if;
  insert into public.songs(id, title, artist, art, preview, url) values (s->>'trackId', left(s->>'trackName',300), left(s->>'artistName',300), replace(coalesce(s->>'artworkUrl100',''),'100x100','600x600'), coalesce(s->>'previewUrl',''), s->>'trackViewUrl') on conflict (id) do nothing;
  t := case when random() < .35 then '' when b.lang = 'fr' then fr[1 + floor(random() * 8)::int] else en[1 + floor(random() * 8)::int] end;
  insert into public.posts(user_id, song_id, text, mood, at) values (p_bot, s->>'trackId', t, b.moods[1 + floor(random() * array_length(b.moods, 1))::int], p_at);
  insert into public.library(user_id, song_id, kind, at) values (p_bot, s->>'trackId', case when random() < .5 then 'playlist' else 'discovery' end, p_at) on conflict do nothing;
  return s->>'trackName';
exception when others then return 'erreur ' || sqlerrm;
end $f$;

create or replace function private.bot_tick() returns text language plpgsql security definer set search_path = '' as $f$
declare v uuid; p public.posts; x float := random();
begin
  select id into v from private.bots order by random() limit 1;
  if x < .6 then return private.bot_post(v); end if;
  select * into p from public.posts where user_id <> v and at > now() - interval '5 days' order by random() limit 1;
  if p.id is null then return private.bot_post(v); end if;
  insert into public.likes(user_id, post_id) values (v, p.id) on conflict do nothing;
  if x > .85 and not exists(select 1 from public.reviews where user_id = v and song_id = p.song_id) then
    insert into public.reviews(user_id, song_id, text) values (v, p.song_id, (array['🔥 Ça tue','😭 Trop beau','🕺 Ça bouge','🎤 Quelle voix','🎹 Quelle prod'])[1 + floor(random() * 5)::int]);
  end if;
  return 'réaction';
end $f$;
revoke all on function private.bot_post(uuid, timestamptz), private.bot_tick() from public, anon, authenticated;
select cron.schedule('bots-pepites', '17 7-22/2 * * *', 'select private.bot_tick()');

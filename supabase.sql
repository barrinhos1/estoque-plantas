-- Estoque das lojas — estrutura do banco no Supabase
-- Cole tudo no SQL Editor do seu projeto Supabase e clique em Run.

create table if not exists public.stock (
  id text primary key,
  data jsonb not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.movs (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  data jsonb not null
);

create or replace function public.touch_updated_at() returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end $$;
drop trigger if exists stock_touch on public.stock;
create trigger stock_touch before update on public.stock for each row execute function public.touch_updated_at();

-- Só quem faz login (a equipe) lê e altera o estoque
alter table public.stock enable row level security;
alter table public.movs enable row level security;

-- Libera as tabelas para a API do site (só usuários logados)
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.stock to authenticated;
grant select, insert on public.movs to authenticated;

drop policy if exists "equipe le estoque" on public.stock;
drop policy if exists "equipe cria estoque" on public.stock;
drop policy if exists "equipe altera estoque" on public.stock;
drop policy if exists "equipe exclui estoque" on public.stock;
drop policy if exists "equipe le movs" on public.movs;
drop policy if exists "equipe registra movs" on public.movs;
create policy "equipe le estoque" on public.stock for select to authenticated using (true);
create policy "equipe cria estoque" on public.stock for insert to authenticated with check (true);
create policy "equipe altera estoque" on public.stock for update to authenticated using (true) with check (true);
create policy "equipe exclui estoque" on public.stock for delete to authenticated using (true);
create policy "equipe le movs" on public.movs for select to authenticated using (true);
create policy "equipe registra movs" on public.movs for insert to authenticated with check (true);

-- Atualização ao vivo entre as lojas
do $$ begin
  begin alter publication supabase_realtime add table public.stock; exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.movs; exception when duplicate_object then null; end;
end $$;

-- Estoque inicial de exemplo (166 plantas). Não sobrescreve o que já existir.
insert into public.stock (id, data) values
  ('jiboia', '{"q":{"v":30,"b":27,"a":9,"i":5}}'),
  ('costela-de-adao', '{"q":{"v":3,"b":1,"a":9,"i":3}}'),
  ('espada-sao-jorge', '{"q":{"v":32,"b":21,"a":15,"i":20}}'),
  ('espada-santa-barbara', '{"q":{"v":35,"b":26,"a":10,"i":20}}'),
  ('zamioculca', '{"q":{"v":8,"b":15,"a":20,"i":4}}'),
  ('lirio-da-paz', '{"q":{"v":26,"b":2,"a":26,"i":10}}'),
  ('samambaia', '{"q":{"v":1,"b":28,"a":5,"i":5}}'),
  ('filodendro-brasil', '{"q":{"v":22,"b":15,"a":13,"i":8}}'),
  ('pacova', '{"q":{"v":31,"b":23,"a":18,"i":6}}'),
  ('guaimbe', '{"q":{"v":15,"b":24,"a":9,"i":21}}'),
  ('anturio', '{"q":{"v":6,"b":5,"a":14,"i":7}}'),
  ('maranta-pavao', '{"q":{"v":28,"b":14,"a":16,"i":17}}'),
  ('calathea-zebrina', '{"q":{"v":15,"b":27,"a":10,"i":12}}'),
  ('calathea-triostar', '{"q":{"v":20,"b":8,"a":5,"i":5}}'),
  ('ficus-lyrata', '{"q":{"v":11,"b":17,"a":14,"i":13}}'),
  ('falsa-seringueira', '{"q":{"v":26,"b":4,"a":6,"i":15}}'),
  ('ficus-benjamina', '{"q":{"v":35,"b":7,"a":8,"i":19}}'),
  ('aglaonema', '{"q":{"v":15,"b":28,"a":6,"i":9}}'),
  ('comigo-ninguem-pode', '{"q":{"v":25,"b":8,"a":8,"i":20}}'),
  ('peperomia', '{"q":{"v":5,"b":2,"a":26,"i":0}}'),
  ('peperomia-melancia', '{"q":{"v":8,"b":1,"a":7,"i":15}}'),
  ('pilea', '{"q":{"v":25,"b":17,"a":18,"i":18}}'),
  ('hera', '{"q":{"v":16,"b":25,"a":15,"i":13}}'),
  ('clorofito', '{"q":{"v":0,"b":22,"a":19,"i":4}}'),
  ('dracena-marginata', '{"q":{"v":6,"b":5,"a":5,"i":8}}'),
  ('pau-dagua', '{"q":{"v":12,"b":27,"a":19,"i":8}}'),
  ('bambu-da-sorte', '{"q":{"v":36,"b":3,"a":13,"i":13}}'),
  ('begonia-rex', '{"q":{"v":6,"b":3,"a":23,"i":5}}'),
  ('begonia-maculata', '{"q":{"v":12,"b":8,"a":10,"i":4}}'),
  ('singonio', '{"q":{"v":0,"b":6,"a":9,"i":13}}'),
  ('fitonia', '{"q":{"v":20,"b":9,"a":14,"i":20}}'),
  ('lambari', '{"q":{"v":16,"b":27,"a":18,"i":13}}'),
  ('coracao-roxo', '{"q":{"v":16,"b":5,"a":2,"i":3}}'),
  ('asplenio', '{"q":{"v":25,"b":20,"a":1,"i":4}}'),
  ('avenca', '{"q":{"v":31,"b":16,"a":19,"i":0}}'),
  ('chifre-de-veado', '{"q":{"v":21,"b":22,"a":10,"i":18}}'),
  ('alocasia-amazonica', '{"q":{"v":15,"b":25,"a":15,"i":20}}'),
  ('orelha-de-elefante', '{"q":{"v":5,"b":22,"a":5,"i":14}}'),
  ('croton', '{"q":{"v":19,"b":11,"a":8,"i":15}}'),
  ('hoya', '{"q":{"v":29,"b":29,"a":3,"i":15}}'),
  ('ripsalis', '{"q":{"v":31,"b":8,"a":6,"i":6}}'),
  ('cheflera', '{"q":{"v":29,"b":14,"a":20,"i":14}}'),
  ('arvore-da-felicidade', '{"q":{"v":3,"b":30,"a":3,"i":6}}'),
  ('dinheiro-em-penca', '{"q":{"v":15,"b":18,"a":14,"i":1}}'),
  ('palmeira-rafis', '{"q":{"v":2,"b":10,"a":6,"i":4}}'),
  ('areca-bambu', '{"q":{"v":1,"b":4,"a":9,"i":6}}'),
  ('camedorea', '{"q":{"v":9,"b":12,"a":3,"i":2}}'),
  ('palmeira-leque', '{"q":{"v":1,"b":6,"a":6,"i":8}}'),
  ('fenix', '{"q":{"v":6,"b":12,"a":1,"i":3}}'),
  ('palmeira-imperial', '{"q":{"v":10,"b":4,"a":9,"i":4}}'),
  ('rabo-de-raposa', '{"q":{"v":2,"b":5,"a":8,"i":6}}'),
  ('cica', '{"q":{"v":1,"b":5,"a":3,"i":4}}'),
  ('orquidea-phalaenopsis', '{"q":{"v":31,"b":37,"a":14,"i":1}}'),
  ('orquidea-dendrobium', '{"q":{"v":35,"b":26,"a":10,"i":17}}'),
  ('orquidea-cattleya', '{"q":{"v":39,"b":23,"a":14,"i":20}}'),
  ('orquidea-chuva-de-ouro', '{"q":{"v":20,"b":24,"a":4,"i":13}}'),
  ('violeta-africana', '{"q":{"v":31,"b":33,"a":31,"i":10}}'),
  ('kalanchoe', '{"q":{"v":29,"b":1,"a":20,"i":12}}'),
  ('begonia-semperflorens', '{"q":{"v":25,"b":75,"a":20,"i":27}}'),
  ('gerbera', '{"q":{"v":36,"b":20,"a":4,"i":8}}'),
  ('crisantemo', '{"q":{"v":24,"b":38,"a":34,"i":8}}'),
  ('azaleia', '{"q":{"v":42,"b":40,"a":28,"i":26}}'),
  ('rosa-miniatura', '{"q":{"v":50,"b":15,"a":30,"i":14}}'),
  ('roseira', '{"q":{"v":28,"b":38,"a":17,"i":6}}'),
  ('hortensia', '{"q":{"v":25,"b":25,"a":8,"i":13}}'),
  ('bromelia-guzmania', '{"q":{"v":18,"b":9,"a":22,"i":3}}'),
  ('bromelia-imperial', '{"q":{"v":36,"b":6,"a":25,"i":19}}'),
  ('bromelia-vriesea', '{"q":{"v":36,"b":31,"a":33,"i":13}}'),
  ('lirio', '{"q":{"v":28,"b":6,"a":26,"i":24}}'),
  ('amarilis', '{"q":{"v":3,"b":3,"a":11,"i":3}}'),
  ('gardenia', '{"q":{"v":31,"b":25,"a":25,"i":22}}'),
  ('primavera', '{"q":{"v":12,"b":2,"a":16,"i":5}}'),
  ('hibisco', '{"q":{"v":25,"b":6,"a":17,"i":8}}'),
  ('ixora', '{"q":{"v":22,"b":21,"a":13,"i":8}}'),
  ('lavanda', '{"q":{"v":19,"b":11,"a":20,"i":20}}'),
  ('petunia', '{"q":{"v":1,"b":28,"a":45,"i":21}}'),
  ('maria-sem-vergonha', '{"q":{"v":25,"b":69,"a":20,"i":3}}'),
  ('tagetes', '{"q":{"v":96,"b":61,"a":62,"i":49}}'),
  ('amor-perfeito', '{"q":{"v":61,"b":76,"a":42,"i":32}}'),
  ('boca-de-leao', '{"q":{"v":32,"b":72,"a":63,"i":44}}'),
  ('geranio', '{"q":{"v":45,"b":16,"a":23,"i":18}}'),
  ('vinca', '{"q":{"v":62,"b":3,"a":65,"i":31}}'),
  ('onze-horas', '{"q":{"v":96,"b":1,"a":56,"i":38}}'),
  ('agapanto', '{"q":{"v":35,"b":38,"a":34,"i":24}}'),
  ('moreia', '{"q":{"v":26,"b":17,"a":33,"i":11}}'),
  ('estrelitzia', '{"q":{"v":44,"b":38,"a":9,"i":16}}'),
  ('heliconia', '{"q":{"v":20,"b":39,"a":6,"i":28}}'),
  ('alpinia', '{"q":{"v":16,"b":36,"a":4,"i":24}}'),
  ('jasmim-manga', '{"q":{"v":32,"b":8,"a":30,"i":6}}'),
  ('manaca-de-cheiro', '{"q":{"v":11,"b":8,"a":1,"i":8}}'),
  ('camelia', '{"q":{"v":39,"b":19,"a":25,"i":23}}'),
  ('flor-de-maio', '{"q":{"v":40,"b":8,"a":9,"i":13}}'),
  ('lisianthus', '{"q":{"v":26,"b":15,"a":0,"i":22}}'),
  ('rosa-do-deserto', '{"q":{"v":44,"b":19,"a":20,"i":1}}'),
  ('coroa-de-cristo', '{"q":{"v":26,"b":17,"a":33,"i":10}}'),
  ('clivia', '{"q":{"v":1,"b":24,"a":20,"i":24}}'),
  ('bico-de-papagaio', '{"q":{"v":69,"b":62,"a":0,"i":40}}'),
  ('echeveria', '{"q":{"v":55,"b":11,"a":36,"i":5}}'),
  ('planta-jade', '{"q":{"v":29,"b":17,"a":29,"i":12}}'),
  ('babosa', '{"q":{"v":41,"b":37,"a":31,"i":19}}'),
  ('haworthia', '{"q":{"v":15,"b":27,"a":31,"i":22}}'),
  ('colar-de-perolas', '{"q":{"v":0,"b":26,"a":11,"i":22}}'),
  ('rabo-de-burro', '{"q":{"v":8,"b":40,"a":8,"i":20}}'),
  ('planta-fantasma', '{"q":{"v":46,"b":9,"a":35,"i":17}}'),
  ('orelha-de-gato', '{"q":{"v":46,"b":44,"a":14,"i":4}}'),
  ('agave', '{"q":{"v":14,"b":13,"a":11,"i":10}}'),
  ('pata-de-elefante', '{"q":{"v":30,"b":23,"a":31,"i":15}}'),
  ('mandacaru', '{"q":{"v":19,"b":44,"a":12,"i":16}}'),
  ('orelha-de-coelho', '{"q":{"v":40,"b":38,"a":5,"i":18}}'),
  ('mammillaria', '{"q":{"v":54,"b":37,"a":29,"i":20}}'),
  ('cacto-bola', '{"q":{"v":50,"b":26,"a":18,"i":14}}'),
  ('manjericao', '{"q":{"v":3,"b":66,"a":31,"i":15}}'),
  ('alecrim', '{"q":{"v":75,"b":3,"a":16,"i":49}}'),
  ('hortela', '{"q":{"v":2,"b":61,"a":58,"i":42}}'),
  ('salsinha', '{"q":{"v":108,"b":58,"a":68,"i":15}}'),
  ('cebolinha', '{"q":{"v":60,"b":54,"a":25,"i":21}}'),
  ('tomilho', '{"q":{"v":38,"b":56,"a":20,"i":18}}'),
  ('oregano', '{"q":{"v":81,"b":49,"a":76,"i":29}}'),
  ('salvia', '{"q":{"v":35,"b":66,"a":41,"i":25}}'),
  ('capim-limao', '{"q":{"v":62,"b":19,"a":65,"i":61}}'),
  ('boldo', '{"q":{"v":92,"b":56,"a":61,"i":53}}'),
  ('pimenta-dedo-de-moca', '{"q":{"v":25,"b":38,"a":27,"i":31}}'),
  ('tomate-cereja', '{"q":{"v":3,"b":0,"a":69,"i":38}}'),
  ('alface', '{"q":{"v":59,"b":63,"a":36,"i":24}}'),
  ('rucula', '{"q":{"v":29,"b":2,"a":2,"i":41}}'),
  ('morango', '{"q":{"v":24,"b":42,"a":26,"i":18}}'),
  ('limao-taiti', '{"q":{"v":6,"b":8,"a":4,"i":4}}'),
  ('jabuticabeira', '{"q":{"v":10,"b":3,"a":3,"i":8}}'),
  ('pitangueira', '{"q":{"v":9,"b":13,"a":2,"i":1}}'),
  ('acerola', '{"q":{"v":2,"b":11,"a":4,"i":10}}'),
  ('amoreira', '{"q":{"v":8,"b":4,"a":8,"i":6}}'),
  ('goiabeira', '{"q":{"v":12,"b":2,"a":7,"i":4}}'),
  ('mangueira', '{"q":{"v":2,"b":1,"a":7,"i":3}}'),
  ('bananeira', '{"q":{"v":4,"b":6,"a":10,"i":6}}'),
  ('mexerica', '{"q":{"v":15,"b":7,"a":12,"i":5}}'),
  ('roma', '{"q":{"v":2,"b":4,"a":3,"i":1}}'),
  ('maracuja', '{"q":{"v":8,"b":11,"a":6,"i":1}}'),
  ('buxinho', '{"q":{"v":36,"b":24,"a":20,"i":2}}'),
  ('murta', '{"q":{"v":12,"b":28,"a":4,"i":14}}'),
  ('pingo-de-ouro', '{"q":{"v":11,"b":10,"a":6,"i":1}}'),
  ('tuia', '{"q":{"v":9,"b":28,"a":20,"i":1}}'),
  ('podocarpo', '{"q":{"v":26,"b":8,"a":6,"i":13}}'),
  ('clusia', '{"q":{"v":6,"b":27,"a":18,"i":13}}'),
  ('cordiline', '{"q":{"v":2,"b":17,"a":3,"i":21}}'),
  ('formio', '{"q":{"v":30,"b":25,"a":4,"i":9}}'),
  ('ipe-amarelo', '{"q":{"v":6,"b":22,"a":17,"i":10}}'),
  ('ipe-roxo', '{"q":{"v":24,"b":19,"a":5,"i":4}}'),
  ('resede', '{"q":{"v":29,"b":20,"a":8,"i":7}}'),
  ('pata-de-vaca', '{"q":{"v":36,"b":16,"a":11,"i":17}}'),
  ('grama-esmeralda', '{"q":{"v":36,"b":0,"a":18,"i":40}}'),
  ('grama-sao-carlos', '{"q":{"v":2,"b":25,"a":54,"i":11}}'),
  ('grama-amendoim', '{"q":{"v":108,"b":23,"a":31,"i":50}}'),
  ('grama-preta', '{"q":{"v":29,"b":81,"a":38,"i":45}}'),
  ('aspargo-pendente', '{"q":{"v":111,"b":2,"a":11,"i":34}}'),
  ('liriope', '{"q":{"v":1,"b":82,"a":15,"i":1}}'),
  ('tumbergia-azul', '{"q":{"v":10,"b":7,"a":5,"i":10}}'),
  ('sapatinho-de-judia', '{"q":{"v":0,"b":4,"a":0,"i":4}}'),
  ('alamanda', '{"q":{"v":10,"b":9,"a":4,"i":2}}'),
  ('jasmim-dos-poetas', '{"q":{"v":4,"b":12,"a":8,"i":1}}'),
  ('unha-de-gato', '{"q":{"v":1,"b":6,"a":12,"i":4}}'),
  ('lagrima-de-cristo', '{"q":{"v":3,"b":4,"a":8,"i":7}}'),
  ('jasmim-estrela', '{"q":{"v":15,"b":3,"a":0,"i":6}}'),
  ('papiro', '{"q":{"v":6,"b":9,"a":8,"i":1}}'),
  ('ninfeia', '{"q":{"v":6,"b":9,"a":0,"i":2}}'),
  ('dioneia', '{"q":{"v":8,"b":6,"a":4,"i":0}}'),
  ('sarracenia', '{"q":{"v":10,"b":5,"a":8,"i":2}}')
on conflict (id) do nothing;

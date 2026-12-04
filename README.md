# ScubaLog

Diário digital de mergulhos (logbook) feito em Flutter para a disciplina de Programação Móvel do IFBA.

- **Avaliação I:** só o front-end, com os dados em arquivos JSON dentro do app. A versão entregue está na tag [`avaliacao-1`](https://github.com/thiagofrdev/ScubaLog/tree/avaliacao-1).
- **Avaliação II (esta versão):** os JSON foram substituídos **totalmente** por serviços web em containers Docker (Python + Flask + MySQL + nginx), e as listas usam **lazy-loading**.

## O que o app faz

- **Visitante:** vê os mergulhos públicos de outros mergulhadores e os detalhes de cada um.
- **Usuário logado:** tem o seu próprio logbook e pode adicionar (botão **+**), editar e excluir os próprios mergulhos. Também vê estatísticas dos seus mergulhos, pode favoritar mergulhos (e filtrar só os favoritos no Explorar) e sai (logoff) pelo menu da conta.
- **Listas com lazy-loading:** o Explorar e o Meu Logbook chegam de 4 em 4 mergulhos. A próxima página é pedida ao servidor quando a rolagem chega perto do fim; puxar a lista para baixo recarrega.
- **Botão voltar do Android:** volta para a tela anterior, como a seta da barra superior; no Explorar, fecha o app.
- **Preferências** (botão ⚙️ na barra superior): idioma (português, inglês ou espanhol), unidades (métrico ou imperial) e tema (automático, claro ou escuro). As preferências ficam só no app; não são dados do logbook.
- **Servidor fora do ar:** a tela de abertura e as listas mostram uma mensagem com o botão **Tentar novamente**.

## Arquitetura

```
 App Flutter (emulador)                      Docker (pasta backend/)
 ──────────────────────                      ───────────────────────────────────────────
 Explorar / Detalhes  ── HTTP ──▶  dives      :5101 ─┐
 Meu Logbook / Form   ── HTTP ──▶  dives      :5101  │
 Corações (♥)         ── HTTP ──▶  favorites  :5102  ├──▶ database (MySQL) :5106
 Login                ── HTTP ──▶  users      :5103  │
 Estatísticas         ── HTTP ──▶  statistics :5104 ─┘
 Fotos dos mergulhos  ── HTTP ──▶  files (nginx) :5105
```

Cada serviço web roda no seu próprio container. O banco de dados e o servidor de arquivos também.

| Container  | Porta no PC | O que faz |
|------------|-------------|-----------|
| dives      | 5101 | feed público, logbook, detalhes, criar/editar/excluir mergulho |
| favorites  | 5102 | favoritos de cada usuário |
| users      | 5103 | login (as senhas ficam no banco só como hash SHA-256) |
| statistics | 5104 | totais do logbook, calculados no SQL |
| files      | 5105 | nginx com as fotos dos mergulhos |
| database   | 5106 | MySQL 8 (usuário `root`, senha `admin`, banco `scubalog`) |

Os dados que antes estavam em `assets/json/public_dives.json` e `assets/json/user_dives.json` estão agora em [`backend/database/scubalog.sql`](backend/database/scubalog.sql), com mais 12 mergulhos públicos para a paginação aparecer. As fotos saíram de `assets/images/` e estão em `backend/files/`.

## Pré-requisitos

- [Docker Desktop](https://www.docker.com/products/docker-desktop/)
- [Flutter SDK](https://docs.flutter.dev/get-started/install), canal stable, versão 3.47 ou mais nova
- Android Studio com o Android SDK e um emulador criado. Para criar o emulador: *Device Manager → Create Virtual Device*.

## Como rodar

### 1. Subir o back-end

Com o Docker Desktop aberto, dentro da pasta `backend`:

```bash
docker compose up -d --build
```

Na primeira vez, o MySQL leva alguns segundos para criar o banco; os serviços só sobem depois que ele está pronto. Para conferir: `docker compose ps` (todos `Up`) ou abrir <http://localhost:5101/public/0/4> no navegador.

- Parar: `docker compose down`
- Zerar o banco (voltar aos dados originais): `docker compose down -v` e subir de novo
- Ver as requisições chegando (bom para ver o lazy-loading): `docker compose logs -f dives`

### 2. Rodar o app

Na raiz do projeto:

```bash
flutter pub get
flutter emulators --launch <id>     # "flutter emulators" lista os disponíveis
flutter run
```

Os endereços dos serviços ficam em [`lib/services.dart`](lib/services.dart):

- emulador Android → `10.0.2.2` (é o "localhost" do computador visto de dentro do emulador);
- `flutter run -d chrome` → `localhost` (os serviços liberam CORS);
- celular de verdade → troque `server` pelo IP do computador na rede (`ipconfig`).

O `AndroidManifest.xml` tem a permissão `INTERNET` e `usesCleartextTraffic="true"`, porque os serviços usam `http://`.

### Testes

```bash
flutter test
```

Os testes usam um servidor falso (`MockClient` do pacote `http`), então rodam sem o Docker.

## Usuários de teste

As contas estão na tabela `users` do banco.

| Nome       | E-mail             | Senha  |
|------------|--------------------|--------|
| Ana Costa  | ana@scubalog.com   | 123456 |
| Bruno Lima | bruno@scubalog.com | 123456 |

Na tela de login, tocar numa conta de teste preenche os campos automaticamente.

## Rotas dos serviços

Todos os serviços têm `GET /` (informações) e `GET /available` (responde 200 se estiver no ar). As operações de escrita respondem `{"status": "ok", "error": ""}` ou `{"status": "error", "error": "..."}`.

### dives (5101)

| Método | Rota | O que faz |
|---|---|---|
| GET | `/public/<ultimo_id>/<tamanho>` | Página do feed público. **Paginação por cursor:** comece com `ultimo_id = 0` e depois use o `id` do último mergulho recebido. |
| GET | `/public/<ultimo_id>/<tamanho>/favorites/<usuario>` | Mesma coisa, só com os favoritos do usuário. |
| GET | `/logbook/<usuario>/<offset>/<tamanho>` | Página do logbook, do mais recente para o mais antigo. **Paginação por offset:** como a ordem é por data, o app informa quantos mergulhos já recebeu. |
| GET | `/dive/<id>` | Um mergulho (404 se não existir). |
| POST | `/dive/<usuario>` | Cria um mergulho no logbook. Corpo: JSON com `location`, `date`, `maxDepthMeters`, `bottomTimeMinutes` e os campos opcionais. Responde o `id` criado. |
| PUT | `/dive/<usuario>/<id>` | Edita um mergulho do próprio usuário. |
| DELETE | `/dive/<usuario>/<id>` | Exclui um mergulho do próprio usuário (os favoritos dele somem junto). |

### favorites (5102)

| Método | Rota | O que faz |
|---|---|---|
| GET | `/favorites/<usuario>` | Lista com os ids favoritos, ex.: `[101, 110]` |
| POST | `/favorite/<usuario>/<mergulho>` | Favorita (não duplica). |
| DELETE | `/favorite/<usuario>/<mergulho>` | Desfavorita. |

### users (5103)

| Método | Rota | O que faz |
|---|---|---|
| POST | `/login` | Corpo: `{"email": "...", "password": "..."}`. Responde `{"id", "name", "email"}` ou 401. |

### statistics (5104)

| Método | Rota | O que faz |
|---|---|---|
| GET | `/statistics/<usuario>` | Total de mergulhos, tempo de fundo, profundidade máxima e média, último mergulho e local mais frequente. |

### files (5105)

As fotos ficam em `http://localhost:5105/<arquivo>`, por exemplo <http://localhost:5105/dive_1.jpg>.

### Exemplos

```bash
curl http://localhost:5101/public/0/4
curl http://localhost:5101/logbook/1/0/4
curl -X POST -H "Content-Type: application/json" -d "{\"email\":\"ana@scubalog.com\",\"password\":\"123456\"}" http://localhost:5103/login
curl -X POST http://localhost:5102/favorite/1/101
```

## Créditos das imagens

Todas as fotos vêm do [Wikimedia Commons](https://commons.wikimedia.org). Elas foram recortadas e redimensionadas para o app.

| Arquivo | Foto | Autor | Licença |
|---------|------|-------|---------|
| `dive_1.jpg` | [Parque Nacional Marinho de Fernando de Noronha](https://commons.wikimedia.org/wiki/File:Parque_Nacional_Marinho_de_Fernando_de_Noronha_-_Jo%C3%A3o_Paulo_Marques_DAndretta_12.jpg) | João D'Andretta | CC BY-SA 4.0 |
| `dive_2.jpg` | [Scuba Diver](https://commons.wikimedia.org/wiki/File:Scuba_Diver.jpg) | Dr. Ondřej Havelka | CC BY-SA 4.0 |
| `dive_3.jpg` | [FGBNMS diver fish circle](https://commons.wikimedia.org/wiki/File:FGBNMS_-_diver_fish_circle_-_Emma_Hickerson_NOAA_(27026785561).jpg) | Emma Hickerson / NOAA | Domínio público |
| `dive_4.jpg` | [Aquatic animal coral diver](https://commons.wikimedia.org/wiki/File:Aquatic_animal_coral_diver_-_Credit_to_https_homegets.com_(49005454818).jpg) | David Stewart | CC BY 2.0 |
| `dive_5.jpg` | [NOAA diver photographing reef Tutuila](https://commons.wikimedia.org/wiki/File:NOAA_diver_photographing_reef_Tutuila_2023.png) | NOAA Fisheries / Jeff Milisen | Domínio público |
| `dive_6.jpg` | [Female scuba diver swims with a young male Manta ray](https://commons.wikimedia.org/wiki/File:Female_scuba_diver_swims_with_a_young_male_Manta_ray_-_Kona_district,_Hawaii.jpg) | Steve Dunleavy | CC BY 2.0 |
| `dive_7.jpg` | [Hammerhead school in Galapagos](https://commons.wikimedia.org/wiki/File:Bogenstirn-Hammerhaie_Sphyrna_lewini_Schule_in_Galapagos.jpg) | kdaniel20816 | CC0 |
| `dive_8.jpg` | [FKNMS diver over shipwreck](https://commons.wikimedia.org/wiki/File:FKNMS_diver_over_shipwreck_(48770613618).jpg) | National Marine Sanctuaries / NOAA | Domínio público |
| `dive_9.jpg` | [Diver and sea turtle](https://commons.wikimedia.org/wiki/File:Diver_and_seaturle.jpg) | Kstranger | CC0 |
| `default_dive.jpg` | [Giant oceanic manta ray with diver](https://commons.wikimedia.org/wiki/File:Giant_oceanic_manta_ray_with_diver.jpg) | Elias Levy | CC BY 2.0 |

## Estrutura

```
backend/
├── docker-compose.yml         # sobe os 6 containers
├── database/scubalog.sql      # tabelas e dados (carregado na 1ª vez que o MySQL sobe)
├── files/                     # fotos dos mergulhos (servidas pelo nginx)
├── dockerfiles/
│   ├── python/                # imagem dos 4 serviços Flask (+ requirements.txt)
│   └── nginx/                 # imagem do servidor de arquivos
└── services/
    ├── database.py            # acesso ao MySQL e rotas comuns (usado pelos 4 serviços)
    ├── dives/dives.py
    ├── favorites/favorites.py
    ├── users/users.py
    └── statistics/statistics.py
lib/
├── main.dart                  # app + MainScreen (troca de telas pelo enum)
├── state_manager.dart         # enum InDisplay + StateManager (provider)
├── services.dart              # endereços dos serviços e chamadas HTTP (pacote http)
├── authenticator.dart         # login pelo serviço users
├── translations.dart          # textos em PT/EN/ES + formatação de datas
├── units.dart                 # sistema métrico/imperial
├── models/                    # User, Dive
├── screens/                   # abertura, explorar, detalhes, login, meu logbook, estatísticas, formulário
└── components/                # LazyDiveList (lazy-loading), DiveCard, DiveImage, ErrorMessage, ...
```

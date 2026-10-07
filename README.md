# ScubaLog

Diário digital de mergulhos (logbook) feito em Flutter para a disciplina de Programação Móvel do IFBA, na Avaliação I. É só front-end: os dados vêm de arquivos JSON estáticos.

- **Visitante:** vê os mergulhos públicos de outros mergulhadores e os detalhes de cada um.
- **Usuário logado:** tem o seu próprio logbook e pode adicionar (botão **+**), editar e excluir os próprios mergulhos. Também vê estatísticas dos seus mergulhos, pode favoritar mergulhos (e filtrar só os favoritos no Explorar) e sai (logoff) pelo menu da conta.
- **Botão voltar do Android:** volta para a tela anterior, como a seta da barra superior; no Explorar, fecha o app.
- **Preferências** (botão ⚙️ na barra superior):
  - idioma: português (padrão), inglês ou espanhol. As traduções ficam em `lib/translations.dart`.
  - unidades: sistema métrico (m, °C, kg, bar) ou imperial (ft, °F, lb, psi). Os dados ficam sempre em métrico; a conversão é feita só na exibição e no formulário, em `lib/units.dart`.
  - tema: automático (segue o celular), claro ou escuro.

## Pré-requisitos

- [Flutter SDK](https://docs.flutter.dev/get-started/install), canal stable, versão 3.47 ou mais nova
- Android Studio com o Android SDK e um emulador criado. Para criar o emulador: *Device Manager → Create Virtual Device*. Também serve um celular Android com depuração USB ativada.

## Como rodar

```bash
flutter pub get
flutter emulators                   # lista os emuladores disponíveis
flutter emulators --launch <id>     # abre um emulador
flutter run
```

## Usuários de teste

O login é simulado: as contas ficam fixas no código, em `lib/authenticator.dart`.

| Nome       | E-mail             | Senha  |
|------------|--------------------|--------|
| Ana Costa  | ana@scubalog.com   | 123456 |
| Bruno Lima | bruno@scubalog.com | 123456 |

Na tela de login, tocar numa conta de teste preenche os campos automaticamente.

## Sobre os dados

- Os mergulhos são lidos de `assets/json/public_dives.json` e `assets/json/user_dives.json` quando o app abre.
- Tudo o que muda durante o uso (mergulhos adicionados, editados ou excluídos, favoritos, idioma, unidades e tema) fica **só em memória**. Ao fechar o app, os dados voltam ao que está nos JSON. Isso é intencional: o back-end é tema da Avaliação II.
- As fotos em `assets/images/` vêm do Wikimedia Commons (créditos abaixo) e podem ser trocadas, desde que os nomes dos arquivos continuem os mesmos.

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
lib/
├── main.dart            # app + MainScreen (troca de telas pelo enum)
├── state_manager.dart   # enum InDisplay + StateManager (provider)
├── authenticator.dart   # login simulado
├── translations.dart    # textos em PT/EN/ES + formatação de datas
├── units.dart           # sistema métrico/imperial: conversões e formatação de números
├── models/              # User, Dive
├── screens/             # splash, explorar, detalhes, login, meu logbook, estatísticas, formulário
└── components/          # DiveCard, DiveImage, StatCard, LoadingIndicator, MainScaffold
```

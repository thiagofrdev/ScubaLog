# ScubaLog

Diário digital de mergulhos (logbook) feito em Flutter para a disciplina de Programação Móvel do IFBA, na Avaliação I. É só front-end: os dados vêm de arquivos JSON estáticos.

- **Visitante:** vê os mergulhos públicos de outros mergulhadores e os detalhes de cada um.
- **Usuário logado:** tem o seu próprio logbook, vê estatísticas dos seus mergulhos, pode favoritar mergulhos e sair (logoff) pelo menu da conta.
- **Idiomas:** português (padrão), inglês e espanhol. Para trocar, use o botão 🌐 na barra superior. As traduções ficam em `lib/translations.dart`.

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
- Tudo o que muda durante o uso, como os favoritos, fica **só em memória**. Ao fechar o app, os dados voltam ao que está nos JSON. Isso é intencional: o back-end é tema da Avaliação II.
- As imagens em `assets/images/` são placeholders e podem ser trocadas por fotos reais, desde que os nomes dos arquivos continuem os mesmos.

## Estrutura

```
lib/
├── main.dart            # app + MainScreen (troca de telas pelo enum)
├── state_manager.dart   # enum InDisplay + StateManager (provider)
├── authenticator.dart   # login simulado
├── translations.dart    # textos em PT/EN/ES + formatação de datas e números
├── models/              # User, Dive
├── screens/             # splash, explorar, detalhes, login, meu logbook, estatísticas
└── components/          # DiveCard, DiveImage, StatCard, LoadingIndicator, MainScaffold
```

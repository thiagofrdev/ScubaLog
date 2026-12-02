import 'state_manager.dart';

/// Languages the user can choose. Portuguese is the default.
enum AppLanguage { pt, en, es }

/// Name of each language, always written in the language itself.
const languageNames = {
  AppLanguage.pt: 'Português',
  AppLanguage.en: 'English',
  AppLanguage.es: 'Español',
};

/// All the texts shown on screen, one map per language.
/// Every map must have the same keys (a unit test checks it).
const Map<AppLanguage, Map<String, String>> _texts = {
  AppLanguage.pt: {
    // General
    'splashTagline': 'Seu diário de mergulho, sempre com você',
    'back': 'Voltar',
    'preferences': 'Preferências',
    'language': 'Idioma',
    'units': 'Unidades',
    'metric': 'Métrico (m, °C, kg, bar)',
    'imperial': 'Imperial (ft, °F, lb, psi)',
    'theme': 'Tema',
    'themeSystem': 'Automático (do celular)',
    'themeLight': 'Claro',
    'themeDark': 'Escuro',
    'account': 'Conta',
    'login': 'Entrar',
    'logout': 'Sair',
    'addFavorite': 'Adicionar aos favoritos',
    'removeFavorite': 'Remover dos favoritos',
    'byDiver': 'por {name}',
    // Back-end
    'connecting': 'Conectando ao servidor...',
    'serverError': 'Não foi possível conectar ao servidor.',
    'serverErrorHint': 'Verifique se os containers do back-end estão rodando.',
    'tryAgain': 'Tentar novamente',
    'saveError': 'Não foi possível salvar o mergulho. Tente de novo.',
    'deleteError': 'Não foi possível excluir o mergulho. Tente de novo.',
    'favoriteError': 'Não foi possível atualizar o favorito.',
    // Explore
    'exploreTitle': 'Explorar',
    'loadingDives': 'Carregando mergulhos...',
    'guestBanner': 'Entre para favoritar mergulhos e ter seu próprio logbook.',
    'onlyFavorites': 'Só favoritos',
    'noFavorites': 'Nenhum favorito ainda. Toque no coração de um mergulho para guardá-lo aqui.',
    // My Logbook
    'myLogbookTitle': 'Meu Logbook',
    'loadingLogbook': 'Carregando seu logbook...',
    'emptyLogbookTitle': 'Nenhum mergulho registrado',
    'emptyLogbookText': 'Toque em + para registrar seu primeiro mergulho.',
    'newDive': 'Novo mergulho',
    // Dive form
    'editDive': 'Editar mergulho',
    'mainInfo': 'Informações principais',
    'optionalDetails': 'Detalhes opcionais',
    'requiredFields': '* campos obrigatórios',
    'location': 'Local',
    'date': 'Data',
    'notInformed': 'Não informado',
    'save': 'Salvar',
    'diveSaved': 'Mergulho salvo!',
    'requiredField': 'Campo obrigatório',
    'invalidNumber': 'Número inválido',
    'mustBePositive': 'Deve ser maior que zero',
    'maxValue': 'Máximo: {max}',
    // Edit / delete
    'edit': 'Editar',
    'delete': 'Excluir',
    'cancel': 'Cancelar',
    'deleteTitle': 'Excluir mergulho?',
    'deleteMessage': 'O mergulho em {location} será removido do seu logbook.',
    'diveDeleted': 'Mergulho excluído.',
    // Details
    'detailsTitle': 'Detalhes',
    'diveNotFound': 'Mergulho não encontrado.',
    'maxDepth': 'Profundidade máxima',
    'bottomTime': 'Tempo de fundo',
    'waterTemp': 'Temperatura da água',
    'visibility': 'Visibilidade',
    'gas': 'Gás',
    'tankSize': 'Cilindro',
    'startPressure': 'Pressão inicial',
    'endPressure': 'Pressão final',
    'weight': 'Lastro',
    'seaConditions': 'Condições do mar',
    'buddy': 'Dupla',
    'equipment': 'Equipamento',
    'notes': 'Observações',
    'gasAir': 'Ar',
    'seaCalm': 'Calmo',
    'seaModerate': 'Moderado',
    'seaRough': 'Agitado',
    // Login
    'loginWelcome': 'Bem-vindo de volta!',
    'loginSubtitle': 'Entre para ter seu próprio logbook e favoritar mergulhos.',
    'email': 'E-mail',
    'password': 'Senha',
    'invalidCredentials': 'E-mail ou senha inválidos.',
    'continueAsGuest': 'Continuar como visitante',
    'testAccounts': 'Contas de teste (senha 123456) — toque para preencher',
    // Statistics
    'statisticsTitle': 'Estatísticas',
    'loadingStatistics': 'Calculando estatísticas...',
    'totalDives': 'Mergulhos',
    'totalBottomTime': 'Tempo total de fundo',
    'averageDepth': 'Profundidade média',
    'lastDive': 'Último mergulho',
    'favoriteSpot': 'Local mais frequente',
    'divesCount': '{count} mergulhos',
    'oneDive': '1 mergulho',
    'emptyStatisticsText': 'Registre mergulhos para ver suas estatísticas.',
  },
  AppLanguage.en: {
    // General
    'splashTagline': 'Your dive log, always with you',
    'back': 'Back',
    'preferences': 'Preferences',
    'language': 'Language',
    'units': 'Units',
    'metric': 'Metric (m, °C, kg, bar)',
    'imperial': 'Imperial (ft, °F, lb, psi)',
    'theme': 'Theme',
    'themeSystem': 'Automatic (phone setting)',
    'themeLight': 'Light',
    'themeDark': 'Dark',
    'account': 'Account',
    'login': 'Log in',
    'logout': 'Log out',
    'addFavorite': 'Add to favorites',
    'removeFavorite': 'Remove from favorites',
    'byDiver': 'by {name}',
    // Back-end
    'connecting': 'Connecting to the server...',
    'serverError': 'Could not connect to the server.',
    'serverErrorHint': 'Check that the back-end containers are running.',
    'tryAgain': 'Try again',
    'saveError': 'Could not save the dive. Please try again.',
    'deleteError': 'Could not delete the dive. Please try again.',
    'favoriteError': 'Could not update the favorite.',
    // Explore
    'exploreTitle': 'Explore',
    'loadingDives': 'Loading dives...',
    'guestBanner': 'Log in to favorite dives and keep your own logbook.',
    'onlyFavorites': 'Favorites only',
    'noFavorites': 'No favorites yet. Tap the heart on a dive to keep it here.',
    // My Logbook
    'myLogbookTitle': 'My Logbook',
    'loadingLogbook': 'Loading your logbook...',
    'emptyLogbookTitle': 'No dives logged yet',
    'emptyLogbookText': 'Tap + to log your first dive.',
    'newDive': 'New dive',
    // Dive form
    'editDive': 'Edit dive',
    'mainInfo': 'Main information',
    'optionalDetails': 'Optional details',
    'requiredFields': '* required fields',
    'location': 'Location',
    'date': 'Date',
    'notInformed': 'Not informed',
    'save': 'Save',
    'diveSaved': 'Dive saved!',
    'requiredField': 'Required field',
    'invalidNumber': 'Invalid number',
    'mustBePositive': 'Must be greater than zero',
    'maxValue': 'Maximum: {max}',
    // Edit / delete
    'edit': 'Edit',
    'delete': 'Delete',
    'cancel': 'Cancel',
    'deleteTitle': 'Delete dive?',
    'deleteMessage': 'The dive at {location} will be removed from your logbook.',
    'diveDeleted': 'Dive deleted.',
    // Details
    'detailsTitle': 'Details',
    'diveNotFound': 'Dive not found.',
    'maxDepth': 'Max depth',
    'bottomTime': 'Bottom time',
    'waterTemp': 'Water temperature',
    'visibility': 'Visibility',
    'gas': 'Gas',
    'tankSize': 'Tank size',
    'startPressure': 'Start pressure',
    'endPressure': 'End pressure',
    'weight': 'Weight',
    'seaConditions': 'Sea conditions',
    'buddy': 'Buddy',
    'equipment': 'Equipment',
    'notes': 'Notes',
    'gasAir': 'Air',
    'seaCalm': 'Calm',
    'seaModerate': 'Moderate',
    'seaRough': 'Rough',
    // Login
    'loginWelcome': 'Welcome back!',
    'loginSubtitle': 'Log in to keep your own logbook and favorite dives.',
    'email': 'Email',
    'password': 'Password',
    'invalidCredentials': 'Invalid email or password.',
    'continueAsGuest': 'Continue as guest',
    'testAccounts': 'Test accounts (password 123456) — tap to fill in',
    // Statistics
    'statisticsTitle': 'Statistics',
    'loadingStatistics': 'Calculating statistics...',
    'totalDives': 'Dives',
    'totalBottomTime': 'Total bottom time',
    'averageDepth': 'Average depth',
    'lastDive': 'Last dive',
    'favoriteSpot': 'Most frequent spot',
    'divesCount': '{count} dives',
    'oneDive': '1 dive',
    'emptyStatisticsText': 'Log some dives to see your statistics.',
  },
  AppLanguage.es: {
    // General
    'splashTagline': 'Tu bitácora de buceo, siempre contigo',
    'back': 'Volver',
    'preferences': 'Preferencias',
    'language': 'Idioma',
    'units': 'Unidades',
    'metric': 'Métrico (m, °C, kg, bar)',
    'imperial': 'Imperial (ft, °F, lb, psi)',
    'theme': 'Tema',
    'themeSystem': 'Automático (del teléfono)',
    'themeLight': 'Claro',
    'themeDark': 'Oscuro',
    'account': 'Cuenta',
    'login': 'Entrar',
    'logout': 'Salir',
    'addFavorite': 'Añadir a favoritos',
    'removeFavorite': 'Quitar de favoritos',
    'byDiver': 'por {name}',
    // Back-end
    'connecting': 'Conectando con el servidor...',
    'serverError': 'No se pudo conectar con el servidor.',
    'serverErrorHint': 'Verifica que los contenedores del back-end estén en ejecución.',
    'tryAgain': 'Intentar de nuevo',
    'saveError': 'No se pudo guardar la inmersión. Inténtalo de nuevo.',
    'deleteError': 'No se pudo eliminar la inmersión. Inténtalo de nuevo.',
    'favoriteError': 'No se pudo actualizar el favorito.',
    // Explore
    'exploreTitle': 'Explorar',
    'loadingDives': 'Cargando inmersiones...',
    'guestBanner': 'Inicia sesión para marcar favoritos y tener tu propio logbook.',
    'onlyFavorites': 'Solo favoritos',
    'noFavorites': 'Aún no hay favoritos. Toca el corazón de una inmersión para guardarla aquí.',
    // My Logbook
    'myLogbookTitle': 'Mi Logbook',
    'loadingLogbook': 'Cargando tu logbook...',
    'emptyLogbookTitle': 'Ninguna inmersión registrada',
    'emptyLogbookText': 'Toca + para registrar tu primera inmersión.',
    'newDive': 'Nueva inmersión',
    // Dive form
    'editDive': 'Editar inmersión',
    'mainInfo': 'Información principal',
    'optionalDetails': 'Detalles opcionales',
    'requiredFields': '* campos obligatorios',
    'location': 'Lugar',
    'date': 'Fecha',
    'notInformed': 'No informado',
    'save': 'Guardar',
    'diveSaved': '¡Inmersión guardada!',
    'requiredField': 'Campo obligatorio',
    'invalidNumber': 'Número inválido',
    'mustBePositive': 'Debe ser mayor que cero',
    'maxValue': 'Máximo: {max}',
    // Edit / delete
    'edit': 'Editar',
    'delete': 'Eliminar',
    'cancel': 'Cancelar',
    'deleteTitle': '¿Eliminar inmersión?',
    'deleteMessage': 'La inmersión en {location} se quitará de tu logbook.',
    'diveDeleted': 'Inmersión eliminada.',
    // Details
    'detailsTitle': 'Detalles',
    'diveNotFound': 'Inmersión no encontrada.',
    'maxDepth': 'Profundidad máxima',
    'bottomTime': 'Tiempo de fondo',
    'waterTemp': 'Temperatura del agua',
    'visibility': 'Visibilidad',
    'gas': 'Gas',
    'tankSize': 'Botella',
    'startPressure': 'Presión inicial',
    'endPressure': 'Presión final',
    'weight': 'Lastre',
    'seaConditions': 'Estado del mar',
    'buddy': 'Compañero',
    'equipment': 'Equipo',
    'notes': 'Notas',
    'gasAir': 'Aire',
    'seaCalm': 'Calmo',
    'seaModerate': 'Moderado',
    'seaRough': 'Agitado',
    // Login
    'loginWelcome': '¡Bienvenido de nuevo!',
    'loginSubtitle': 'Inicia sesión para tener tu propio logbook y marcar favoritos.',
    'email': 'Correo electrónico',
    'password': 'Contraseña',
    'invalidCredentials': 'Correo o contraseña incorrectos.',
    'continueAsGuest': 'Continuar como invitado',
    'testAccounts': 'Cuentas de prueba (contraseña 123456) — toca para rellenar',
    // Statistics
    'statisticsTitle': 'Estadísticas',
    'loadingStatistics': 'Calculando estadísticas...',
    'totalDives': 'Inmersiones',
    'totalBottomTime': 'Tiempo total de fondo',
    'averageDepth': 'Profundidad media',
    'lastDive': 'Última inmersión',
    'favoriteSpot': 'Lugar más frecuente',
    'divesCount': '{count} inmersiones',
    'oneDive': '1 inmersión',
    'emptyStatisticsText': 'Registra inmersiones para ver tus estadísticas.',
  },
};

/// Keys used by each language (used by the unit test).
Set<String> translationKeys(AppLanguage language) =>
    _texts[language]!.keys.toSet();

/// Returns the text of [key] in the current language.
/// Values between braces are replaced: tr('byDiver', {'name': 'Ana'}).
String tr(String key, [Map<String, String> values = const {}]) {
  var text = _texts[appState.language]![key] ?? key;
  values.forEach((name, value) {
    text = text.replaceAll('{$name}', value);
  });
  return text;
}

/// Translates a value saved in English in the JSON, like "Calm" or "Air".
/// [prefix] + value forms the key (e.g. "sea" + "Calm" = "seaCalm").
/// Values without a translation (e.g. "Nitrox 32") are shown as they are.
String trValue(String prefix, String value) {
  return _texts[appState.language]!['$prefix$value'] ?? value;
}

/// Date from "yyyy-MM-dd" to "14/03/2026" (or "03/14/2026" in English),
/// formatted by hand, without the intl package.
String formatDate(String isoDate) {
  final parts = isoDate.split('-'); // [yyyy, MM, dd]
  if (appState.language == AppLanguage.en) {
    return '${parts[1]}/${parts[2]}/${parts[0]}';
  }
  return '${parts[2]}/${parts[1]}/${parts[0]}';
}

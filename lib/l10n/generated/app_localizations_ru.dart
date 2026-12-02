// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get aboutApp => 'О ngxMobile';

  @override
  String get aboutSync => 'Как работает синхронизация';

  @override
  String get accentColor => 'Акцентный цвет';

  @override
  String get account => 'Аккаунт';

  @override
  String get active => 'Активно';

  @override
  String activeUploads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выполняется $count загрузки',
      many: 'Выполняется $count загрузок',
      few: 'Выполняются $count загрузки',
      one: 'Выполняется $count загрузка',
    );
    return '$_temp0';
  }

  @override
  String get add => 'Добавить';

  @override
  String get addCustomField => 'Добавить поле';

  @override
  String get addDocument => 'Добавить документ';

  @override
  String get addDocumentSubtitle => 'Как добавить документ в Paperless?';

  @override
  String get addFavorite => 'В избранное';

  @override
  String get addFile => 'Загрузить файл';

  @override
  String get addFileSubtitle => 'PDF, изображения или другие файлы на устройстве';

  @override
  String get addHomeWidget => 'Добавить виджет на главный экран';

  @override
  String get addHomeWidgetSubtitle => 'Счётчик входящих с кнопками сканирования и загрузки';

  @override
  String get addNote => 'Добавить заметку';

  @override
  String get addReceiptSubtitle => 'Считать QR-код чека';

  @override
  String get addScanner => 'Сканер';

  @override
  String get addScannerSubtitle => 'Снимите страницы камерой. Края определятся автоматически.';

  @override
  String get addServer => 'Добавить сервер';

  @override
  String get added => 'Добавлено';

  @override
  String get addressBook => 'Адресная книга';

  @override
  String get addressBookEmpty => 'Нет контактов';

  @override
  String get addressBookEmptyHint => 'Добавьте адрес, чтобы использовать его в других письмах.';

  @override
  String get addressBookSubtitle => 'Адреса отправителей и получателей';

  @override
  String get addressCity => 'Город';

  @override
  String get addressCompany => 'Организация';

  @override
  String get addressCompanyOptional => 'Организация (необязательно)';

  @override
  String get addressCountry => 'Страна';

  @override
  String get addressDepartment => 'Отдел';

  @override
  String get addressEmail => 'Электронная почта';

  @override
  String get addressExtraLine => 'Дополнение к адресу';

  @override
  String get addressFirstName => 'Имя';

  @override
  String get addressFurtherDetails => 'Дополнительные сведения';

  @override
  String get addressIncomplete => 'Укажите хотя бы имя и адрес';

  @override
  String get addressLastName => 'Фамилия';

  @override
  String get addressPhone => 'Телефон';

  @override
  String get addressPostalCode => 'Почтовый индекс';

  @override
  String get addressSalutation => 'Обращение';

  @override
  String get addressState => 'Регион';

  @override
  String get addressStreet => 'Улица и номер дома';

  @override
  String get addressTitle => 'Титул';

  @override
  String get allDocuments => 'Все документы';

  @override
  String get allow => 'Разрешить';

  @override
  String get alreadyArchived => 'Документа уже нет во входящих.';

  @override
  String get apiToken => 'Токен API';

  @override
  String get apiTokenHint => 'Токен доступен в профиле Paperless-ngx, в разделе «Токен авторизации API».';

  @override
  String get app => 'Приложение';

  @override
  String get appLock => 'Блокировка приложения';

  @override
  String get appLockEnabled => 'Блокировка включена';

  @override
  String get appLockOff => 'Блокировка выключена';

  @override
  String get appLockOn => 'Блокировка включена';

  @override
  String get appLockSubtitle => 'Запрашивать PIN-код при открытии приложения';

  @override
  String get appLocked => 'ngxMobile заблокирован';

  @override
  String get appTagline => 'Мобильный клиент Paperless-ngx';

  @override
  String get appTitle => 'ngxMobile';

  @override
  String get appearance => 'Внешний вид';

  @override
  String get appearanceSubtitle => 'Тема, цвета и вид списка';

  @override
  String get apply => 'Применить';

  @override
  String get applyTemplateMessage => 'Тема и текст текущего письма будут заменены.';

  @override
  String applyTemplateTitle(String name) {
    return 'Применить «$name»?';
  }

  @override
  String get archive => 'В архив (убрать теги входящих)';

  @override
  String archived(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В архив отправлено $count документа',
      many: 'В архив отправлено $count документов',
      few: 'В архив отправлено $count документа',
      one: 'В архив отправлен $count документ',
    );
    return '$_temp0';
  }

  @override
  String get archivedFile => 'Архивная версия';

  @override
  String get asn => 'Архивный номер (ASN)';

  @override
  String asnInvalid(String value) {
    return 'Недопустимый ASN: $value';
  }

  @override
  String get asnNotFoundMessage => 'Документ не найден.';

  @override
  String get asnNotFoundOffline => 'В локальной копии нет подходящего документа.';

  @override
  String asnNotFoundTitle(int asn) {
    return 'Нет документа с ASN $asn';
  }

  @override
  String get asnPrefix => 'Префикс ASN';

  @override
  String get asnPrefixHint =>
      'Укажите значение PAPERLESS_CONSUMER_ASN_BARCODE_PREFIX вашего сервера (по умолчанию ASN). Поддерживаются и наклейки с одним номером.';

  @override
  String get asnStickers => 'Наклейки ASN';

  @override
  String get asnUploadWith => 'Загрузить с этим ASN';

  @override
  String get authPassword => 'Пароль';

  @override
  String get authToken => 'Токен API';

  @override
  String get autoOfflineFavorites => 'Хранить избранное офлайн';

  @override
  String get autoOfflineFavoritesSubtitle => 'Автоматически скачивать файлы избранных документов';

  @override
  String get autoSync => 'Автоматическая синхронизация';

  @override
  String autoSyncEvery(int minutes) {
    return 'Автосинхронизация каждые $minutes мин';
  }

  @override
  String get autoSyncOff => 'Автосинхронизация выключена';

  @override
  String get autoSyncSubtitle => 'При открытом приложении и периодически в фоне';

  @override
  String get autoUpdateCheck => 'Автоматически проверять обновления';

  @override
  String get autoUpdateCheckSubtitle => 'Не чаще раза в день. Запросы только к api.github.com.';

  @override
  String get automatic => 'Автоматически';

  @override
  String get backgroundLimitations =>
      'Для фоновой синхронизации используются WorkManager на Android и фоновое обновление приложений на iOS. Время запуска определяет система. На Android синхронизация запускается не чаще раза в 15 минут, в режиме энергосбережения или Doze обычно реже. На iOS обычно несколько раз в день.';

  @override
  String get biometricNotEnrolled => 'На устройстве не настроено распознавание отпечатка пальца или лица';

  @override
  String get biometricUnlock => 'Разблокировка по биометрии';

  @override
  String get biometricUnlockSubtitle => 'Отпечаток пальца или Face ID. PIN-код остаётся резервным способом.';

  @override
  String get biometricUnsupported => 'Устройство не поддерживает биометрию';

  @override
  String get blockScreenshots => 'Блокировать снимки экрана';

  @override
  String get blockScreenshotsSubtitle => 'Запрещает делать снимки и видеозапись экрана приложения';

  @override
  String get caCertificate => 'Сертификат своего центра сертификации';

  @override
  String get caCertificateHint =>
      'Для этого сервера приложение доверяет сертификатам, выданным указанным центром сертификации.';

  @override
  String get caCertificateNone => 'Не выбран. Нажмите, чтобы импортировать файл PEM или DER.';

  @override
  String get cacheCleared => 'Кэш очищен';

  @override
  String get cacheLimit => 'Лимит кэша';

  @override
  String get cached => 'Кэш';

  @override
  String get camera => 'Камера';

  @override
  String get cameraPermissionDenied => 'Доступ к камере запрещён';

  @override
  String get cameraUnavailable => 'Камера недоступна';

  @override
  String get cancel => 'Отмена';

  @override
  String get cannotDeleteAllPages => 'Нужно оставить хотя бы одну страницу';

  @override
  String get certificateExpired => 'Срок действия истёк';

  @override
  String get certificateFingerprint => 'Отпечаток SHA-256';

  @override
  String get certificateInvalid =>
      'Не удалось прочитать сертификат. Проверьте пароль и формат файла: PKCS#12 или PEM с закрытым ключом.';

  @override
  String get certificateIssuer => 'Кем выдан';

  @override
  String get certificatePassword => 'Пароль сертификата';

  @override
  String certificatePasswordTitle(String name) {
    return 'Пароль для «$name»';
  }

  @override
  String get certificateSelfSigned => 'Самоподписанный';

  @override
  String get certificateSubject => 'Кому выдан';

  @override
  String get certificateValidity => 'Срок действия';

  @override
  String get certificates => 'Сертификаты';

  @override
  String certificatesConfigured(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Настроено $count сертификата',
      many: 'Настроено $count сертификатов',
      few: 'Настроено $count сертификата',
      one: 'Настроен $count сертификат',
    );
    return '$_temp0';
  }

  @override
  String get certificatesSaved => 'Сертификаты сохранены';

  @override
  String get certificatesSubtitle =>
      'Клиентский сертификат (mTLS), свой центр сертификации и самоподписанные сертификаты';

  @override
  String get cfAddCondition => 'Добавить условие';

  @override
  String get cfByValue => 'Значение';

  @override
  String cfConditionContains(String name, String text) {
    return 'Поле «$name» содержит «$text»';
  }

  @override
  String cfConditionExists(String name) {
    return 'Поле «$name» заполнено';
  }

  @override
  String get cfContains => 'Содержит';

  @override
  String get cfFilterEmpty =>
      'Фильтруйте документы по значениям пользовательских полей, например по диапазону сумм или сроку оплаты.';

  @override
  String get cfFrom => 'От';

  @override
  String get cfHasField => 'Есть поле';

  @override
  String cfHasFieldHint(String name) {
    return 'Показывает документы с полем «$name» при любом его значении.';
  }

  @override
  String get cfTo => 'До';

  @override
  String get cfTypeBoolean => 'Да/нет';

  @override
  String get cfTypeDate => 'Дата';

  @override
  String get cfTypeDocumentLink => 'Ссылка на документ';

  @override
  String get cfTypeInteger => 'Целое число';

  @override
  String get cfTypeLongText => 'Длинный текст';

  @override
  String get cfTypeMonetary => 'Денежная сумма';

  @override
  String get cfTypeNumber => 'Число';

  @override
  String get cfTypeSelect => 'Выбор из списка';

  @override
  String get cfTypeText => 'Текст';

  @override
  String get cfTypeUrl => 'Ссылка';

  @override
  String get changeDelete => 'Удаление';

  @override
  String get changeLayout => 'Изменить расположение';

  @override
  String get changePin => 'Изменить PIN-код';

  @override
  String get changelog => 'Что нового';

  @override
  String get changelogInstalled => 'Установлено';

  @override
  String get changelogSubtitle => 'Изменения в каждой версии';

  @override
  String get changelogUnreleased => 'В разработке';

  @override
  String get channelNewDocuments => 'Новые документы';

  @override
  String get channelSync => 'Синхронизация';

  @override
  String get channelUpdates => 'Обновления приложения';

  @override
  String get channelUploads => 'Загрузки';

  @override
  String get checkForUpdates => 'Проверить обновления';

  @override
  String get checkInterval => 'Интервал проверки';

  @override
  String get checkingForUpdates => 'Проверяем обновления…';

  @override
  String get checksum => 'Контрольная сумма (MD5)';

  @override
  String get chooseFiles => 'Файлы';

  @override
  String get chooseRecipient => 'Выбрать получателя';

  @override
  String get chooseSender => 'Выбрать отправителя';

  @override
  String get clear => 'Очистить';

  @override
  String get clearCache => 'Очистить кэш';

  @override
  String get clearCacheMessage =>
      'Кэшированные файлы и миниатюры будут удалены. Документы для офлайн-доступа сохранятся.';

  @override
  String get clearDateFilter => 'Сбросить фильтр по дате';

  @override
  String get clearFinished => 'Убрать завершённые';

  @override
  String get clearHistory => 'Очистить';

  @override
  String get clearLog => 'Очистить журнал';

  @override
  String get clearSelection => 'Снять выделение';

  @override
  String get clientCertificate => 'Клиентский сертификат (mTLS)';

  @override
  String get clientCertificateFromFile => 'Импортировать файл';

  @override
  String get clientCertificateFromFileSubtitle =>
      '.p12, .pfx или PEM. Файл хранится в приложении в зашифрованном виде.';

  @override
  String get clientCertificateFromSystem => 'Из хранилища сертификатов Android';

  @override
  String get clientCertificateFromSystemSubtitle =>
      'Использовать сертификат, установленный на устройстве. Ключ остаётся в Android и используется без экспорта.';

  @override
  String get clientCertificateHint =>
      'Приложение предъявляет сертификат при работе с API, загрузке, скачивании, фоновой синхронизации и едином входе, если сервер или обратный прокси требует взаимной аутентификации TLS. Сертификат хранится в зашифрованном виде только на этом устройстве.';

  @override
  String get clientCertificateNone => 'Не выбран. Нажмите, чтобы импортировать файл .p12, .pfx или PEM.';

  @override
  String clientCertificateSystem(String alias) {
    return 'Хранилище сертификатов Android: $alias';
  }

  @override
  String get color => 'Цвет';

  @override
  String get configured => 'Настроено';

  @override
  String get confirmBiometric => 'Подтвердите включение разблокировки по биометрии';

  @override
  String get conflictResolved => 'Конфликт разрешён';

  @override
  String get conflicts => 'Конфликты';

  @override
  String get conflictsExplanation =>
      'Эти документы изменились на сервере после ваших правок офлайн. Обе версии сохранены. Выберите нужную.';

  @override
  String conflictsNeedAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Требуют решения $count конфликта',
      many: 'Требуют решения $count конфликтов',
      few: 'Требуют решения $count конфликта',
      one: 'Требует решения $count конфликт',
    );
    return '$_temp0';
  }

  @override
  String get connect => 'Подключиться';

  @override
  String connectionDetails(String version, int api, String user) {
    return 'Paperless-ngx $version · API v$api · выполнен вход как $user';
  }

  @override
  String get connectionFailed => 'Не удалось подключиться';

  @override
  String get connectionOk => 'Подключение установлено';

  @override
  String get copied => 'Скопировано в буфер обмена';

  @override
  String get copy => 'Копировать';

  @override
  String get copyContent => 'Копировать содержимое';

  @override
  String get copyReport => 'Копировать отчёт';

  @override
  String get correspondent => 'Корреспондент';

  @override
  String get correspondents => 'Корреспонденты';

  @override
  String get country => 'Страна';

  @override
  String get countryNotSpecified => 'Не указано';

  @override
  String createLabel(String name) {
    return 'Создать «$name»';
  }

  @override
  String createLabelTitle(String kind) {
    return 'Создание: $kind';
  }

  @override
  String get createNew => 'Создать';

  @override
  String get createShareLink => 'Создать ссылку для общего доступа';

  @override
  String get created => 'Создано';

  @override
  String get currency => 'Валюта';

  @override
  String get currencyHint =>
      'Трёхбуквенный код, например EUR или USD. Если оставить поле пустым, будет использована валюта сервера.';

  @override
  String get customFields => 'Пользовательские поля';

  @override
  String get customFieldsShort => 'Поля';

  @override
  String get customRange => 'Другой период…';

  @override
  String get dashboard => 'Главный экран';

  @override
  String get dashboardSectionsHint => 'Выберите разделы главного экрана и настройте их порядок.';

  @override
  String get dataAndSync => 'Данные и синхронизация';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня назад',
      many: '$count дней назад',
      few: '$count дня назад',
      one: '$count день назад',
    );
    return '$_temp0';
  }

  @override
  String get defaultInboxOnly => 'По умолчанию показывать только входящие';

  @override
  String get defaultInboxOnlySubtitle => 'Вкладка «Документы» открывается с фильтром «Входящие»';

  @override
  String get defaultSort => 'Сортировка по умолчанию';

  @override
  String get defaultTemplates => 'Стандартные шаблоны';

  @override
  String get delete => 'Удалить';

  @override
  String get deleteAnyway => 'Всё равно удалить';

  @override
  String deleteConflictMessage(String time) {
    return 'Документ изменился на сервере ($time) после того, как вы удалили его офлайн.';
  }

  @override
  String get deleteContactTitle => 'Удалить контакт?';

  @override
  String deleteDocumentsMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В корзину на сервере будет перемещено $count документа.',
      many: 'В корзину на сервере будет перемещено $count документов.',
      few: 'В корзину на сервере будут перемещены $count документа.',
      one: 'В корзину на сервере будет перемещён $count документ.',
    );
    return '$_temp0';
  }

  @override
  String deleteDocumentsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалить $count документа?',
      many: 'Удалить $count документов?',
      few: 'Удалить $count документа?',
      one: 'Удалить $count документ?',
    );
    return '$_temp0';
  }

  @override
  String get deleteLabelMessage => 'Эта метка будет убрана из всех документов. Сами документы сохранятся.';

  @override
  String deleteLabelTitle(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String get deleteLetterFiledMessage =>
      'Будет удалено только письмо из приложения. Документ в Paperless-ngx сохранится.';

  @override
  String get deleteLetterMessage => 'Черновик будет удалён безвозвратно.';

  @override
  String get deleteLetterTitle => 'Удалить письмо?';

  @override
  String get deleteNote => 'Удалить заметку?';

  @override
  String get deleteNoteMessage => 'Действие нельзя отменить.';

  @override
  String get deleteOriginal => 'Затем удалить оригинал';

  @override
  String get deleteOriginals => 'Удалить оригиналы';

  @override
  String get deleteOriginalsHint => 'После успешного создания нового документа';

  @override
  String get deletePages => 'Удалить страницы';

  @override
  String deletePagesConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Из документа будет удалено $count страницы.',
      many: 'Из документа будут удалены $count выбранных страниц.',
      few: 'Из документа будут удалены $count выбранные страницы.',
      one: 'Из документа будет удалена $count выбранная страница.',
    );
    return '$_temp0';
  }

  @override
  String get deletePagesHint => 'Нажмите на страницы, которые хотите удалить';

  @override
  String get deletePermanently => 'Удалить навсегда';

  @override
  String deletePermanentlyMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count документа будут удалены безвозвратно. Действие нельзя отменить.',
      many: '$count документов будут удалены безвозвратно. Действие нельзя отменить.',
      few: '$count документа будут удалены безвозвратно. Действие нельзя отменить.',
      one: '$count документ будет удалён безвозвратно. Действие нельзя отменить.',
    );
    return '$_temp0';
  }

  @override
  String deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $count документа',
      many: 'Удалено $count документов',
      few: 'Удалено $count документа',
      one: 'Удалён $count документ',
    );
    return '$_temp0';
  }

  @override
  String deletedOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'При подключении будет удалено $count документа',
      many: 'При подключении будет удалено $count документов',
      few: 'При подключении будут удалены $count документа',
      one: 'При подключении будет удалён $count документ',
    );
    return '$_temp0';
  }

  @override
  String deletedPermanently(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Безвозвратно удалено $count документа',
      many: 'Безвозвратно удалено $count документов',
      few: 'Безвозвратно удалено $count документа',
      one: 'Безвозвратно удалён $count документ',
    );
    return '$_temp0';
  }

  @override
  String get detailsAssignment => 'Классификация';

  @override
  String get detailsDates => 'Даты';

  @override
  String get detailsFile => 'Файл';

  @override
  String get diagnostics => 'Диагностика';

  @override
  String get diagnosticsExplanation =>
      'Технические сведения для устранения неполадок. Журнал хранится только в памяти, токены и пароли из него скрыты. Автоматической отправки нет.';

  @override
  String get disable => 'Выключить';

  @override
  String get disableAppLock => 'Выключить блокировку приложения?';

  @override
  String get disableAppLockMessage => 'Любой, у кого есть доступ к устройству, сможет открыть ваши документы.';

  @override
  String get discard => 'Отменить';

  @override
  String get discardChange => 'Отменить это изменение?';

  @override
  String get discardChangeMessage => 'На этом устройстве будет восстановлена версия с сервера.';

  @override
  String get discardChanges => 'Отменить изменения?';

  @override
  String get discardChangesMessage => 'Ваши правки будут потеряны.';

  @override
  String documentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count документа',
      many: '$count документов',
      few: '$count документа',
      one: '$count документ',
      zero: 'Нет документов',
    );
    return '$_temp0';
  }

  @override
  String get documentId => 'ID документа';

  @override
  String get documentList => 'Список документов';

  @override
  String get documentNotFound => 'Документ не найден';

  @override
  String get documentNotFoundMessage => 'Возможно, документ удалён или у вас нет прав на просмотр.';

  @override
  String get documentType => 'Тип документа';

  @override
  String get documentTypes => 'Типы документов';

  @override
  String get documents => 'Документы';

  @override
  String get downloadApk => 'Скачать APK';

  @override
  String downloadProgress(int percent) {
    return 'Скачивание… $percent %';
  }

  @override
  String get downloading => 'Скачивание';

  @override
  String get duplicateLetter => 'Скопировать письмо';

  @override
  String get duplicateTemplate => 'Скопировать шаблон';

  @override
  String get dynamicColor => 'Динамический цвет';

  @override
  String get dynamicColorSubtitle => 'Использовать цвета обоев';

  @override
  String get dynamicColorUnsupported => 'Требуется Android 12 или новее';

  @override
  String get edit => 'Изменить';

  @override
  String get editContact => 'Изменить контакт';

  @override
  String get editDocument => 'Изменить документ';

  @override
  String get editLabelTitle => 'Изменить';

  @override
  String get editLetter => 'Изменить письмо';

  @override
  String get editOfflineHint =>
      'Нет подключения. Приложение сохранит правки на устройстве и синхронизирует их автоматически. Если на сервере есть более свежая версия, приложение сообщит о конфликте.';

  @override
  String get editPages => 'Изменить страницы';

  @override
  String get editServer => 'Изменить сервер';

  @override
  String get editTags => 'Изменить теги';

  @override
  String get editTemplate => 'Изменить шаблон';

  @override
  String get emptyTrash => 'Очистить корзину';

  @override
  String get enterAsn => 'Введите ASN';

  @override
  String get enterPin => 'Введите PIN-код';

  @override
  String get errorCaCertificate => 'Не удалось прочитать сертификат центра сертификации. Нужен файл PEM или DER.';

  @override
  String get errorCancelled => 'Отменено.';

  @override
  String get errorCertificate =>
      'Нет доверия к сертификату сервера. В разделе «Сертификаты» импортируйте сертификат центра сертификации или подтвердите доверие к сертификату сервера.';

  @override
  String get errorClientCertificate =>
      'Сервер требует клиентский сертификат или отклонил указанный. Импортируйте действительный клиентский сертификат в разделе «Сертификаты».';

  @override
  String errorClientCertificateDetails(String details) {
    return 'Сервер требует клиентский сертификат или отклонил указанный. Импортируйте действительный клиентский сертификат в разделе «Сертификаты». ($details)';
  }

  @override
  String get errorForbidden => 'У вас нет прав на это действие.';

  @override
  String get errorLocal => 'Ошибка локального хранилища.';

  @override
  String get errorNetwork => 'Не удалось связаться с сервером. Проверьте подключение.';

  @override
  String get errorNotFound => 'На сервере ничего не найдено.';

  @override
  String get errorNotPaperless => 'По этому адресу API Paperless-ngx не найден.';

  @override
  String errorServer(String code) {
    return 'Ошибка сервера (HTTP $code).';
  }

  @override
  String get errorTimeout => 'Сервер слишком долго не отвечает.';

  @override
  String get errorUnauthorized => 'Токен API недействителен или срок его действия истёк.';

  @override
  String get errorUnknown => 'Произошла непредвиденная ошибка.';

  @override
  String errorUnsupportedServer(String details) {
    return 'Сервер не поддерживается: $details';
  }

  @override
  String get errorUnsupportedServerGeneric => 'Эта версия сервера не поддерживается.';

  @override
  String errorValidation(String details) {
    return 'Сервер отклонил данные: $details';
  }

  @override
  String get errorValidationGeneric => 'Сервер отклонил данные.';

  @override
  String get errorWrongCredentials => 'Неверное имя пользователя или пароль.';

  @override
  String get exitFullscreen => 'Выйти из полноэкранного режима';

  @override
  String get failedChanges => 'С ошибкой';

  @override
  String get favoriteAdded => 'Добавлено в избранное';

  @override
  String get favoriteRemoved => 'Удалено из избранного';

  @override
  String get fieldRequired => 'Заполните это поле';

  @override
  String get fileLetter => 'Сохранить в Paperless';

  @override
  String fileLetterMessage(String name) {
    return 'Готовое письмо будет загружено на сервер «$name».';
  }

  @override
  String get fileLetterTitle => 'Сохранить письмо в Paperless?';

  @override
  String get fileNotOffline => 'Файл недоступен офлайн.';

  @override
  String get filePickerLocked =>
      'ngxMobile заблокирован. Откройте и разблокируйте приложение, чтобы выбрать документы.';

  @override
  String get filterDate => 'Дата';

  @override
  String get flashlight => 'Фонарик';

  @override
  String get floatingNavBar => 'Плавающая панель навигации';

  @override
  String get floatingNavBarSubtitle => 'Скруглённая панель поверх содержимого';

  @override
  String get formatBold => 'Полужирный';

  @override
  String get formatBullet => 'Маркированный список';

  @override
  String get formatItalic => 'Курсив';

  @override
  String get formatUnderline => 'Подчёркивание';

  @override
  String get fromAddressBook => 'Из адресной книги';

  @override
  String get fullSync => 'Полная синхронизация';

  @override
  String get fullscreen => 'Полноэкранный режим';

  @override
  String get gallery => 'Галерея';

  @override
  String get general => 'Основные';

  @override
  String get generalSubtitle => 'Язык, стартовая страница, сортировка и главный экран';

  @override
  String get go => 'Перейти';

  @override
  String get goToPage => 'Перейти к странице';

  @override
  String get hide => 'Скрыть';

  @override
  String get hideInAppSwitcher => 'Скрывать содержимое в списке недавних приложений';

  @override
  String get hideInAppSwitcherSubtitle => 'В списке недавних приложений вместо документов будет заставка';

  @override
  String get historyCreated => 'Создание';

  @override
  String get historyDeleted => 'Удаление';

  @override
  String get historyUnavailable => 'История недоступна';

  @override
  String get historyUnavailableMessage => 'Журнал аудита отключён на сервере или у вас нет прав на просмотр.';

  @override
  String get historyUpdated => 'Изменение';

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часа',
      many: '$count часов',
      few: '$count часа',
      one: '$count час',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часа назад',
      many: '$count часов назад',
      few: '$count часа назад',
      one: '$count час назад',
    );
    return '$_temp0';
  }

  @override
  String get httpWarning =>
      'Соединение не зашифровано. Токен и документы передаются открытым текстом. Используйте HTTP только в доверенной локальной сети или через VPN.';

  @override
  String get httpWarningShort => 'Незашифрованное соединение (HTTP)';

  @override
  String get inbox => 'Входящие';

  @override
  String get inboxAllDone => 'Новых входящих больше нет';

  @override
  String get inboxEmpty => 'Во входящих пусто.';

  @override
  String get inboxTag => 'Тег входящих';

  @override
  String get inboxTagHint => 'Этот тег автоматически присваивается новым документам.';

  @override
  String inboxWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Во входящих ждут $count документа',
      many: 'Во входящих ждут $count документов',
      few: 'Во входящих ждут $count документа',
      one: 'Во входящих ждёт $count документ',
    );
    return '$_temp0';
  }

  @override
  String get includePrereleases => 'Включать предварительные версии';

  @override
  String get info => 'Сведения';

  @override
  String get integration => 'Интеграция';

  @override
  String get invalidNumber => 'Введите допустимое число';

  @override
  String get invalidUrl => 'Введите корректный адрес HTTP или HTTPS';

  @override
  String get iosUpdateHint => 'В iOS обновления устанавливаются через App Store или TestFlight.';

  @override
  String get justNow => 'только что';

  @override
  String get keepMine => 'Оставить свою версию';

  @override
  String get keepServer => 'Оставить версию с сервера';

  @override
  String get keyChainInstall => 'Установить сертификат';

  @override
  String get keyChainInstallFailed =>
      'Установить сертификат в Android не удалось. Можно импортировать файл прямо в приложение.';

  @override
  String get keyChainNothingChosenMessage =>
      'Android не передал сертификат. Обычно это означает, что в хранилище Android ещё нет клиентского сертификата или он установлен как «Сертификат Wi-Fi». Приложениям доступны только пользовательские сертификаты для VPN и приложений.\n\nМожно установить файл .p12 или .pfx в хранилище Android сейчас. Система запросит пароль и имя сертификата. Если Android отклонит файл, экспортируйте его с совместимым шифрованием (openssl pkcs12 -export -legacy …) или импортируйте прямо в приложение.';

  @override
  String get keyChainNothingChosenTitle => 'Сертификат не выбран';

  @override
  String get labelDeleted => 'Удалено';

  @override
  String get language => 'Язык';

  @override
  String get last30Days => 'Последние 30 дней';

  @override
  String get last3Months => 'Последние 3 месяца';

  @override
  String lastErrorDetail(String error) {
    return 'Ошибка: $error';
  }

  @override
  String lastSynced(String time) {
    return 'Последняя синхронизация: $time';
  }

  @override
  String get lastYear => 'Последние 12 месяцев';

  @override
  String get layoutComfortable => 'Просторный список (с миниатюрами)';

  @override
  String get layoutCompact => 'Компактный список';

  @override
  String get layoutGrid => 'Сетка';

  @override
  String get legalese =>
      '© 2026 Авторы ngxMobile · Apache License 2.0\nPaperless-ngx и ngxMobile развиваются независимо.';

  @override
  String get letterAlreadyFiled => 'Письмо уже сохранено в Paperless';

  @override
  String get letterClosing => 'Заключительная фраза';

  @override
  String get letterContent => 'Содержимое';

  @override
  String get letterDate => 'Дата';

  @override
  String get letterDefaults => 'Параметры новых писем';

  @override
  String get letterDefaultsHint =>
      'Формат, шрифт и стиль применяются к новым письмам. Для каждого письма их можно изменить отдельно.';

  @override
  String get letterDrafts => 'Черновики';

  @override
  String get letterEnclosures => 'Приложения к письму';

  @override
  String get letterEnclosuresHint => 'Одно приложение на строку';

  @override
  String get letterFiled => 'Письмо сохранено в Paperless';

  @override
  String letterFiling(String name) {
    return 'Сохраняем на сервере «$name»';
  }

  @override
  String get letterFont => 'Шрифт';

  @override
  String get letterFontSans => 'Без засечек';

  @override
  String get letterFontSerif => 'С засечками';

  @override
  String get letterFontSize => 'Размер шрифта';

  @override
  String get letterFooter => 'Нижний колонтитул';

  @override
  String get letterFooterHint => 'Например, банковские реквизиты, до трёх строк';

  @override
  String get letterFormat => 'Формат';

  @override
  String get letterFormatAustria => 'Австрия';

  @override
  String get letterFormatDinA => 'DIN 5008, форма A';

  @override
  String get letterFormatDinB => 'DIN 5008, форма B';

  @override
  String get letterFormatFrance => 'Франция';

  @override
  String get letterFormatSwitzerland => 'Швейцария';

  @override
  String get letterFormatUk => 'Великобритания';

  @override
  String get letterFormatUs => 'US Letter';

  @override
  String get letterIncomplete => 'Укажите отправителя, получателя, тему и текст';

  @override
  String get letterLayout => 'Оформление письма';

  @override
  String get letterMoreOptions => 'Дополнительные параметры';

  @override
  String get letterMoreOptionsSubtitle =>
      'Дата, реквизиты, обращение, заключительная фраза, приложения и нижний колонтитул';

  @override
  String get letterOurReference => 'Наш номер';

  @override
  String get letterPaperless => 'Paperless';

  @override
  String get letterPaperlessHint =>
      'Письмо загружается в PDF. Тема становится названием документа, дата берётся из письма. Приложение укажет выбранного корреспондента, а тип документа и теги возьмёт из раздела «Настройки» → «Письма».';

  @override
  String get letterPlace => 'Место (необязательно)';

  @override
  String get letterQueuedOffline => 'Письмо добавлено в очередь загрузки';

  @override
  String get letterRecipient => 'Получатель';

  @override
  String get letterRecipientEmpty => 'Выберите получателя';

  @override
  String get letterSalutationLine => 'Обращение';

  @override
  String get letterSaved => 'Письмо сохранено';

  @override
  String get letterSender => 'Отправитель';

  @override
  String get letterSenderEmpty => 'Выберите отправителя';

  @override
  String get letterSignatureName => 'Имя под подписью';

  @override
  String get letterStyleClassic => 'Классический';

  @override
  String get letterStyleModern => 'Современный';

  @override
  String get letterSubject => 'Тема';

  @override
  String get letterTemplate => 'Шаблон';

  @override
  String get letterTemplates => 'Шаблоны';

  @override
  String get letterTemplatesSubtitle => 'Встроенные и пользовательские шаблоны писем';

  @override
  String get letterText => 'Текст';

  @override
  String get letterTextHint => 'Начните новый абзац с пустой строки. Для списка поставьте в начале строки «- ».';

  @override
  String get letterYourMessage => 'Ваше письмо от';

  @override
  String get letterYourReference => 'Ваш номер';

  @override
  String get letters => 'Письма';

  @override
  String get lettersEmpty => 'Писем пока нет';

  @override
  String get lettersEmptyHint => 'Создайте письмо с нуля или по шаблону.';

  @override
  String get lettersFiled => 'Письма в Paperless';

  @override
  String get lettersSettingsSubtitle => 'Формат, шрифт, сохранение в Paperless, шаблоны и адресная книга';

  @override
  String get lettersToInbox => 'Добавлять новые письма во входящие';

  @override
  String get lettersToInboxSubtitle =>
      'Paperless отмечает новые документы тегами входящих. Если выключить настройку, теги входящих будут удаляться из загруженных писем, которые вы написали.';

  @override
  String get licenses => 'Лицензии открытого ПО';

  @override
  String get linkDocument => 'Связать с документом';

  @override
  String linkedDocuments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count связанного документа',
      many: '$count связанных документов',
      few: '$count связанных документа',
      one: '$count связанный документ',
    );
    return '$_temp0';
  }

  @override
  String get listLayout => 'Вид списка';

  @override
  String get loading => 'Загрузка…';

  @override
  String get loadingDocument => 'Открываем документ…';

  @override
  String get lockImmediately => 'Сразу при выходе из приложения';

  @override
  String get lockTimeout => 'Блокировать через';

  @override
  String logEntries(int count) {
    return 'Журнал (записей: $count)';
  }

  @override
  String loggedInAs(String name) {
    return 'Вход выполнен как $name';
  }

  @override
  String get makeAvailableOffline => 'Сохранить для офлайн-доступа';

  @override
  String get makingOffline => 'Скачиваем для офлайн-доступа';

  @override
  String get manageServers => 'Управление серверами';

  @override
  String get manageStorage => 'Управление хранилищем';

  @override
  String get merge => 'Объединить';

  @override
  String get mergeChanges => 'Применить только изменения без конфликтов';

  @override
  String get mergeDocuments => 'Объединить документы';

  @override
  String get mergeHint =>
      'Перетащите документы, чтобы изменить порядок. Из выбранного документа будут взяты название, теги и другие данные.';

  @override
  String get mergeQueued => 'Объединённый документ обрабатывается и скоро появится в списке';

  @override
  String get metadataOptional => 'Сведения о документе (необязательно)';

  @override
  String get metadataSource => 'Источник метаданных';

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуты',
      many: '$count минут',
      few: '$count минуты',
      one: '$count минута',
    );
    return '$_temp0';
  }

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуты назад',
      many: '$count минут назад',
      few: '$count минуты назад',
      one: '$count минуту назад',
    );
    return '$_temp0';
  }

  @override
  String get modified => 'Изменено';

  @override
  String get more => 'Ещё';

  @override
  String get moreActions => 'Другие действия';

  @override
  String get motion => 'Анимация';

  @override
  String get name => 'Название';

  @override
  String get navDocuments => 'Документы';

  @override
  String get navFavorites => 'Избранное';

  @override
  String get navHome => 'Главная';

  @override
  String get navMore => 'Ещё';

  @override
  String get navSearch => 'Поиск';

  @override
  String get navigation => 'Навигация';

  @override
  String get never => 'Никогда';

  @override
  String get newContact => 'Новый контакт';

  @override
  String get newDocumentNotificationsOff => 'Уведомления о новых документах выключены';

  @override
  String get newDocumentNotificationsOn => 'Уведомления о новых документах включены';

  @override
  String get newLetter => 'Новое письмо';

  @override
  String get newPin => 'Новый PIN-код (4–8 цифр)';

  @override
  String get newSenderAddress => 'Новый адрес отправителя';

  @override
  String get newTemplate => 'Новый шаблон';

  @override
  String get no => 'Нет';

  @override
  String get noContent => 'Нет текста';

  @override
  String get noContentMessage => 'Paperless-ngx не распознал текст в этом документе.';

  @override
  String get noCustomFieldsOnServer =>
      'На сервере нет пользовательских полей. Их можно создать в веб-интерфейсе Paperless-ngx.';

  @override
  String get noDocuments => 'Нет документов';

  @override
  String get noDocumentsForFilter => 'По текущим фильтрам документы не найдены.';

  @override
  String get noDocumentsMessage => 'Загрузите или отсканируйте первый документ.';

  @override
  String get noFavorites => 'Избранных документов пока нет';

  @override
  String get noFavoritesMessage =>
      'Нажмите звёздочку на документе, чтобы добавить его в избранное. Список хранится на этом устройстве. Файлы можно автоматически сохранять для офлайн-доступа.';

  @override
  String get noFavoritesShort => 'Отмечайте документы звёздочкой, чтобы видеть их здесь.';

  @override
  String get noFilesSelected => 'Отсканируйте документ или выберите файлы, фотографии или изображения.';

  @override
  String get noHistory => 'История пуста';

  @override
  String get noInboxTags => 'На сервере не настроен тег входящих.';

  @override
  String get noLabelsFound => 'Ничего не найдено';

  @override
  String get noNotes => 'Нет заметок';

  @override
  String get noNotesMessage => 'Заметки хранятся на сервере и видны всем, у кого есть доступ к документу.';

  @override
  String get noOfflineDocuments => 'Сохранённых файлов пока нет.';

  @override
  String get noPendingChanges => 'Все изменения отправлены на сервер.';

  @override
  String get noRecentDocuments => 'Здесь появятся документы, которые вы открывали.';

  @override
  String get noResults => 'Ничего не найдено';

  @override
  String get noResultsMessage => 'Попробуйте другой запрос, режим поиска или уберите часть фильтров.';

  @override
  String get noServer => 'Нет сервера';

  @override
  String get noTags => 'Нет тегов';

  @override
  String get noTemplate => 'Без шаблона';

  @override
  String nonConflictingFields(String fields) {
    return 'Изменения без конфликта: $fields';
  }

  @override
  String get none => 'Нет';

  @override
  String get noneSelected => 'Не выбрано';

  @override
  String get notAssigned => 'Не назначено';

  @override
  String get notesOffline => 'Заметки можно добавлять только при подключении к серверу';

  @override
  String get notificationLimitations =>
      'У ngxMobile нет службы push-уведомлений. Приложение проверяет новые документы в фоне и не отправляет данные сторонним сервисам. Время проверок определяет система, поэтому уведомления могут приходить с задержкой. На iOS и при строгом энергосбережении задержка может составлять несколько часов. Чтобы проверки запускались регулярнее, отключите оптимизацию батареи для ngxMobile.';

  @override
  String get notificationNewDocument => 'Новый документ';

  @override
  String get notificationNewDocumentGeneric => 'В Paperless-ngx появился новый документ';

  @override
  String notificationNewDocuments(String count) {
    return 'Новые документы: $count';
  }

  @override
  String get notificationPermissionDenied =>
      'Доступ к уведомлениям запрещён. Его можно разрешить в системных настройках.';

  @override
  String get notificationPreview => 'Показывать названия документов';

  @override
  String get notificationPreviewSample => 'Пример документа';

  @override
  String get notificationPreviewSubtitle =>
      'Если выключить, уведомления будут сообщать о новом документе без его названия';

  @override
  String get notificationSound => 'Звук';

  @override
  String get notificationSyncFailed => 'Не удалось синхронизировать';

  @override
  String notificationSyncFailedBody(String reason) {
    return 'Часть изменений не удалось синхронизировать ($reason). Подробности в ngxMobile.';
  }

  @override
  String notificationUpdateAvailable(String version) {
    return 'Доступна версия ngxMobile $version';
  }

  @override
  String get notificationUploadDone => 'Загрузка завершена';

  @override
  String get notificationUploadFailed => 'Не удалось загрузить';

  @override
  String get notifications => 'Уведомления';

  @override
  String get notificationsBlocked => 'Уведомления заблокированы';

  @override
  String get notificationsBlockedSubtitle => 'Разрешите уведомления от ngxMobile.';

  @override
  String get notifyNewDocuments => 'Новые документы';

  @override
  String get notifyNewDocumentsSubtitle =>
      'Приложение периодически проверяет сервер и уведомляет о документах, добавленных после указанной даты';

  @override
  String get notifySyncErrors => 'Ошибки синхронизации';

  @override
  String get notifyUploads => 'Завершение загрузок и ошибки';

  @override
  String offlineAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Офлайн доступно $count документа',
      many: 'Офлайн доступно $count документов',
      few: 'Офлайн доступны $count документа',
      one: 'Офлайн доступен $count документ',
    );
    return '$_temp0';
  }

  @override
  String get offlineAllDocuments => 'Хранить все документы офлайн';

  @override
  String get offlineAllDocumentsConfirm => 'Скачать';

  @override
  String offlineAllDocumentsConfirmMessage(int count) {
    return 'Приложение скачает все файлы (всего документов: $count) и сохранит их на этом устройстве. Может потребоваться много места и трафика. Если включено «Только по Wi-Fi», скачивание начнётся при подключении к Wi-Fi. Прерванное скачивание продолжится при следующей синхронизации.';
  }

  @override
  String get offlineAllDocumentsConfirmTitle => 'Скачать все документы?';

  @override
  String get offlineAllDocumentsSubtitle =>
      'Во время синхронизации приложение скачивает и обновляет все файлы. Лимит кэша на них не распространяется.';

  @override
  String get offlineAvailable => 'Доступно офлайн';

  @override
  String get offlineBanner => 'Нет подключения. Показаны данные на устройстве. Изменения синхронизируются позже.';

  @override
  String get offlineContent => 'Хранить распознанный текст';

  @override
  String get offlineContentSubtitle => 'Позволяет искать по содержимому без подключения и занимает больше места';

  @override
  String offlineCoverage(int offline, int total) {
    return 'Документов на устройстве: $offline из $total';
  }

  @override
  String get offlineData => 'Данные для офлайн-доступа';

  @override
  String get offlineDocuments => 'Файлы на этом устройстве';

  @override
  String get offlineMirror => 'Хранить метаданные всех документов офлайн';

  @override
  String get offlineMirrorSubtitle => 'Просматривайте, фильтруйте и ищите документы по всему архиву без подключения';

  @override
  String offlineRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В кэш перемещено $count офлайн-копии',
      many: 'В кэш перемещено $count офлайн-копий',
      few: 'В кэш перемещены $count офлайн-копии',
      one: 'В кэш перемещена $count офлайн-копия',
    );
    return '$_temp0';
  }

  @override
  String get offlineSettings => 'Настройки офлайн-доступа';

  @override
  String get offlineStorage => 'Офлайн-хранилище';

  @override
  String get ok => 'ОК';

  @override
  String onDocuments(int count, int total) {
    return 'В документах: $count из $total';
  }

  @override
  String get onboarding1Text =>
      'ngxMobile подключается к вашему серверу Paperless-ngx. Просматривайте документы, ищите и редактируйте их, где бы вы ни были.';

  @override
  String get onboarding1Title => 'Ваши документы под рукой';

  @override
  String get onboarding2Text =>
      'Сканируйте письма камерой, считывайте чеки или отправляйте файлы из других приложений. Распознавание текста выполняет Paperless-ngx.';

  @override
  String get onboarding2Title => 'Сканирование и загрузка';

  @override
  String get onboarding3Text =>
      'Копия архива хранится на устройстве. Правки, сделанные офлайн, синхронизируются при подключении.';

  @override
  String get onboarding3Title => 'Работает офлайн';

  @override
  String get onboarding4Text =>
      'Документы отправляются только на ваш сервер, без облачного хранилища и отслеживания. Данные защищают блокировка приложения, клиентские сертификаты и безопасное хранение токена доступа.';

  @override
  String get onboarding4Title => 'Конфиденциальность и защита';

  @override
  String get onboardingNext => 'Далее';

  @override
  String get onboardingSkip => 'Пропустить';

  @override
  String get onboardingStart => 'Начать';

  @override
  String get open => 'Открыть';

  @override
  String get openDocument => 'Открыть документ';

  @override
  String get openInBrowser => 'Открыть в браузере';

  @override
  String get openWithOtherApp => 'Открыть в другом приложении';

  @override
  String get optional => 'Необязательно';

  @override
  String get organize => 'Упорядочить';

  @override
  String get originalFile => 'Исходный файл';

  @override
  String get ownAddress => 'Свой адрес';

  @override
  String get ownAddressHint => 'Можно использовать как адрес отправителя';

  @override
  String get ownTemplates => 'Мои шаблоны';

  @override
  String get owner => 'Владелец';

  @override
  String pageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count страницы',
      many: '$count страниц',
      few: '$count страницы',
      one: '$count страница',
    );
    return '$_temp0';
  }

  @override
  String pageNumber(int page) {
    return 'Страница $page';
  }

  @override
  String pageOf(int page, int count) {
    return 'Страница $page из $count';
  }

  @override
  String get pageOperationRunning => 'Paperless-ngx изменяет PDF…';

  @override
  String get pageOperationsOnline => 'Для редактирования страниц нужно подключение к серверу';

  @override
  String get pageOverview => 'Обзор страниц';

  @override
  String pageRange(int count) {
    return '1–$count';
  }

  @override
  String get pages => 'Страницы';

  @override
  String pagesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано $count страницы',
      many: 'Выбрано $count страниц',
      few: 'Выбрано $count страницы',
      one: 'Выбрана $count страница',
    );
    return '$_temp0';
  }

  @override
  String get pagesUpdated => 'Документ обновлён';

  @override
  String get paperlessDisclaimer =>
      'ngxMobile — независимый проект с открытым кодом, не связанный с проектом Paperless-ngx. Название «Paperless-ngx» указывает на совместимость.';

  @override
  String get password => 'Пароль';

  @override
  String get passwordNotStoredHint => 'Пароль используется один раз для получения токена API и не сохраняется.';

  @override
  String get pathTemplate => 'Шаблон пути';

  @override
  String get pendingChanges => 'Ожидающие изменения';

  @override
  String get pendingConflict => 'Конфликт: документ также изменился на сервере. Нажмите, чтобы разрешить конфликт.';

  @override
  String get pendingFailed => 'Не удалось сохранить изменение. Нажмите, чтобы узнать подробности.';

  @override
  String get pendingSync => 'Локальные изменения ожидают синхронизации.';

  @override
  String get pinChanged => 'PIN-код изменён';

  @override
  String pinCooldown(int seconds) {
    return 'Слишком много попыток. Повторите через $seconds с.';
  }

  @override
  String pinDigitsEntered(int count) {
    return 'Введено цифр: $count';
  }

  @override
  String get pinLength => 'PIN-код должен содержать от 4 до 8 цифр.';

  @override
  String get pinMismatch => 'PIN-коды не совпадают.';

  @override
  String get pinTooSimple => 'Этот PIN-код слишком легко угадать.';

  @override
  String get pinWrong => 'Неверный PIN-код';

  @override
  String get pinnedOffline => 'Офлайн';

  @override
  String get prerelease => 'Предварительная версия';

  @override
  String get preview => 'Предпросмотр';

  @override
  String get previewUnavailable => 'Предпросмотр недоступен';

  @override
  String get previewUnavailableMessage => 'Приложение не может показать файл этого типа.';

  @override
  String get privacy => 'Конфиденциальность';

  @override
  String get privacyText =>
      'ngxMobile подключается только к указанным вами серверам Paperless-ngx и, если включена проверка обновлений, к api.github.com для поиска новых версий.\n\nПриложение не собирает аналитику и телеметрию, не показывает рекламу и не отправляет отчёты о сбоях сторонним сервисам. Содержимое документов передаётся только на ваш сервер или когда вы явно делитесь файлом.\n\nНа устройстве хранятся профили серверов (токены API в Android Keystore или iOS Keychain), метаданные и при необходимости распознанный текст, скачанные файлы, миниатюры, избранное, история поиска и ожидающие изменения. При удалении профиля сервера удаляются все его локальные данные. При удалении приложения удаляются все его данные.\n\nПриложение использует системный сканер (Google ML Kit на Android, VisionKit на iOS), который обрабатывает изображения на устройстве.';

  @override
  String get profileNameOptional => 'Имя профиля (необязательно)';

  @override
  String get receiptAutoUpload => 'Загружать автоматически';

  @override
  String get receiptAutoUploadSubtitle =>
      'Если включено, чеки сразу сохраняются с указанными тегами. Если выключено, сначала откроется форма загрузки для проверки.';

  @override
  String get receiptDownloadFailed => 'Не удалось скачать чек';

  @override
  String receiptDownloading(String host) {
    return 'Скачиваем чек с $host…';
  }

  @override
  String receiptFiling(String name) {
    return 'Сохраняем чек на сервере «$name»';
  }

  @override
  String get receiptNoDocumentFound => 'На этой странице нет PDF или изображения.';

  @override
  String receiptNoLinkMessage(String value) {
    return 'Код не удалось распознать как ссылку на чек: $value';
  }

  @override
  String get receiptNoLinkTitle => 'Ссылка на чек не найдена';

  @override
  String get receiptQueued => 'Чек сохраняется';

  @override
  String get receiptTseMessage =>
      'Этот QR-код содержит подпись TSE (фискальный код) бумажного чека. Отсканируйте или сфотографируйте сам чек.';

  @override
  String get receiptTseTitle => 'Подпись TSE';

  @override
  String get receiptsAndAsn => 'Чеки и ASN';

  @override
  String get receiptsAndAsnSubtitle => 'Теги и тип документа для чеков, префикс наклеек ASN';

  @override
  String get recentSearches => 'Недавние запросы';

  @override
  String get recentlyAdded => 'Недавно добавленные';

  @override
  String get recentlyOpened => 'Недавно открытые';

  @override
  String get recommendApp => 'Рекомендовать ngxMobile';

  @override
  String get recommendAppSubtitle => 'Поделитесь приложением с друзьями и коллегами';

  @override
  String get recommendSubject => 'ngxMobile — приложение для Paperless-ngx';

  @override
  String recommendText(String url) {
    return 'Я работаю с документами через ngxMobile, приложение для Paperless-ngx: $url';
  }

  @override
  String get reduceMotion => 'Уменьшить анимацию';

  @override
  String get reduceMotionSubtitle => 'Отключает анимацию переходов и декоративные эффекты';

  @override
  String releasedOn(String date) {
    return 'Дата выпуска: $date';
  }

  @override
  String get remove => 'Убрать';

  @override
  String get removeFavorite => 'Убрать из избранного';

  @override
  String removeField(String name) {
    return 'Убрать «$name»';
  }

  @override
  String get removeOffline => 'Удалить офлайн-копию';

  @override
  String get removeServerMessage =>
      'Токен и все данные этого сервера на устройстве будут удалены, включая файлы для офлайн-доступа, избранное и ожидающие изменения. Данные на сервере сохранятся.';

  @override
  String removeServerTitle(String name) {
    return 'Удалить сервер «$name»?';
  }

  @override
  String get repeatPin => 'Повторите PIN-код';

  @override
  String get reportBug => 'Сообщить об ошибке';

  @override
  String get reportBugSubtitle =>
      'Открывает GitHub Issues с техническими сведениями. Адрес сервера и имя пользователя не передаются.';

  @override
  String get reportVulnerability => 'Сообщить об уязвимости';

  @override
  String get reportVulnerabilitySubtitle => 'Отправьте сообщение приватно по инструкции в политике безопасности';

  @override
  String get resetFilters => 'Сбросить';

  @override
  String get resolve => 'Разрешить';

  @override
  String get resolveConflict => 'Разрешить конфликт';

  @override
  String get restore => 'Восстановить';

  @override
  String restored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Восстановлено $count документа',
      many: 'Восстановлено $count документов',
      few: 'Восстановлено $count документа',
      one: 'Восстановлен $count документ',
    );
    return '$_temp0';
  }

  @override
  String get retry => 'Повторить';

  @override
  String get rotate => 'Повернуть';

  @override
  String get rotate180 => 'Повернуть на 180°';

  @override
  String get rotateHint => 'Поворачивает все страницы';

  @override
  String get rotateLeft => 'Повернуть влево';

  @override
  String get rotateRight => 'Повернуть вправо';

  @override
  String rotationDegrees(int degrees) {
    return 'Повернуть на $degrees°';
  }

  @override
  String get salutation => 'Обращение';

  @override
  String get salutationMr => 'Господин';

  @override
  String get salutationMs => 'Госпожа';

  @override
  String get salutationMx => 'Mx';

  @override
  String get salutationNone => 'Без обращения';

  @override
  String get save => 'Сохранить';

  @override
  String get saveDraft => 'Сохранить черновик';

  @override
  String get saveOriginal => 'Сохранить исходный файл';

  @override
  String get saveSearch => 'Сохранить запрос';

  @override
  String get saveToAddressBook => 'Сохранить в адресную книгу';

  @override
  String get saveToDevice => 'Сохранить на устройство';

  @override
  String get saved => 'Сохранено';

  @override
  String get savedOffline => 'Сохранено на устройстве и будет синхронизировано';

  @override
  String get savedSearches => 'Сохранённые запросы';

  @override
  String get savedToDevice => 'Файл сохранён';

  @override
  String get scan => 'Сканировать';

  @override
  String get scanAgain => 'Сканировать заново';

  @override
  String get scanAsn => 'Сканировать наклейку ASN';

  @override
  String get scanAsnHint => 'Поместите наклейку ASN в рамку';

  @override
  String get scanReceipt => 'Сканировать чек';

  @override
  String get scanReceiptHint => 'Поместите QR-код чека в рамку';

  @override
  String get scannerUnavailable => 'Сканер документов недоступен на этом устройстве. Воспользуйтесь камерой.';

  @override
  String get searchContacts => 'Поиск контактов';

  @override
  String get searchDocuments => 'Поиск по документам';

  @override
  String get searchFullTextHint => 'Полнотекстовый поиск';

  @override
  String searchLabels(String kind) {
    return 'Поиск: $kind';
  }

  @override
  String get searchMode => 'Режим поиска';

  @override
  String get searchModeFullText => 'По всему тексту (по релевантности)';

  @override
  String get searchModeTitle => 'Только по названию';

  @override
  String get searchModeTitleContent => 'По названию и содержимому';

  @override
  String get searchSaved => 'Запрос сохранён';

  @override
  String get searchTips => 'Подсказки по поиску';

  @override
  String get searchTipsBody =>
      'Полнотекстовый поиск поддерживает синтаксис Paperless. Например, «invoice correspondent:utility», «tag:tax created:[2025 to 2026]», фразы в кавычках и шаблоны вроде «insur*». Без подключения поиск идёт по названиям и сохранённому содержимому.';

  @override
  String seconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count секунды',
      many: '$count секунд',
      few: '$count секунды',
      one: '$count секунда',
    );
    return '$_temp0';
  }

  @override
  String get sectionOverview => 'Обзор и статус синхронизации';

  @override
  String get sectionQuickActions => 'Быстрые действия';

  @override
  String get security => 'Безопасность';

  @override
  String get securityExplanation =>
      'Токены API хранятся в Android Keystore или iOS Keychain. Приложение хранит только хеш PIN-кода, вычисленный с помощью PBKDF2 с солью. Документы и база данных размещены в закрытом хранилище приложения, защищённом шифрованием файлов на уровне системы.';

  @override
  String get securityUpdateHint => 'Обновление устраняет уязвимости. Установите его при первой возможности.';

  @override
  String get selectAll => 'Выбрать всё';

  @override
  String selectedCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get selectedFiles => 'Выбранные файлы';

  @override
  String get sendTestNotification => 'Отправить тестовое уведомление';

  @override
  String serverInfoDetails(String version, int serverApi, int usedApi, String user) {
    return 'Paperless-ngx $version\nВерсия API сервера: $serverApi\nИспользуемая версия API: $usedApi\nПользователь: $user';
  }

  @override
  String get serverRemoved => 'Сервер удалён';

  @override
  String get serverSection => 'Сервер';

  @override
  String get serverUrl => 'Адрес сервера';

  @override
  String get serverVersion => 'Сервер';

  @override
  String get servers => 'Серверы';

  @override
  String get setCorrespondent => 'Указать корреспондента';

  @override
  String get setDocumentType => 'Указать тип документа';

  @override
  String get setPin => 'Задать PIN-код';

  @override
  String get setStoragePath => 'Указать путь хранения';

  @override
  String get settings => 'Настройки';

  @override
  String get share => 'Поделиться';

  @override
  String get shareLinkCopied => 'Ссылка скопирована в буфер обмена';

  @override
  String get shareLinkExpiry => 'Срок действия ссылки';

  @override
  String get show => 'Показать';

  @override
  String get showAll => 'Показать все';

  @override
  String get showInFilePicker => 'Показывать в системном выборе файлов';

  @override
  String get showInFilePickerLockHint =>
      'Если блокировка приложения включена, документы доступны несколько минут после разблокировки.';

  @override
  String get showInFilePickerSubtitle =>
      'Другие приложения смогут выбирать документы прямо из ngxMobile, например для загрузки или вложения в письмо. Сохранять файлы заранее не нужно.';

  @override
  String get showingOfflineCopy => 'Сервер недоступен. Показана локальная копия.';

  @override
  String get signIn => 'Войти';

  @override
  String get somethingWentWrong => 'Что-то пошло не так';

  @override
  String get sort => 'Сортировка';

  @override
  String get sortAdded => 'Дата добавления';

  @override
  String get sortAscending => 'По возрастанию';

  @override
  String get sortCreated => 'Дата создания';

  @override
  String get sortDescending => 'По убыванию';

  @override
  String get sortModified => 'Последнее изменение';

  @override
  String get sortRelevance => 'Релевантность';

  @override
  String get sortTitle => 'Название';

  @override
  String get sourceCode => 'Исходный код';

  @override
  String get split => 'Разделить';

  @override
  String splitAfterPage(int page) {
    return 'Разделить после страницы $page';
  }

  @override
  String get splitHint => 'Нажмите на ножницы после страницы, чтобы разделить документ в этом месте';

  @override
  String splitParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Будет создано $count документа',
      many: 'Будет создано $count документов',
      few: 'Будет создано $count документа',
      one: 'Будет создан $count документ',
    );
    return '$_temp0';
  }

  @override
  String splitQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Документы обрабатываются и скоро появятся в списке. Всего: $count.',
      many: 'Обрабатывается $count новых документов. Скоро они появятся в списке.',
      few: 'Обрабатываются $count новых документа. Скоро они появятся в списке.',
      one: 'Обрабатывается $count новый документ. Скоро он появится в списке.',
    );
    return '$_temp0';
  }

  @override
  String get ssoAvailable => 'Доступен единый вход';

  @override
  String get ssoChecking => 'Проверяем способы входа…';

  @override
  String ssoFailed(String reason) {
    return 'Не удалось завершить вход ($reason). Попробуйте ещё раз.';
  }

  @override
  String get ssoHint =>
      'Вход выполняется на странице вашего сервера. ngxMobile получает только токен API Paperless и не видит пароль единого входа.';

  @override
  String get ssoOnlyHint =>
      'Сервер поддерживает только единый вход. ngxMobile получает только токен API Paperless и не видит ваш пароль.';

  @override
  String ssoSignInWith(String provider) {
    return 'Войти через $provider';
  }

  @override
  String get startPage => 'Стартовая страница';

  @override
  String get storageCache => 'Кэш документов';

  @override
  String get storageDatabase => 'База данных';

  @override
  String storageDatabaseCount(int count) {
    return 'База данных (документов: $count)';
  }

  @override
  String storageOffline(int count) {
    return 'Документы офлайн ($count)';
  }

  @override
  String get storagePath => 'Путь хранения';

  @override
  String get storagePaths => 'Пути хранения';

  @override
  String get storageThumbnails => 'Миниатюры';

  @override
  String get storageUsedTotal => 'занято на устройстве';

  @override
  String get support => 'Поддержка';

  @override
  String get switchServer => 'Переключить сервер';

  @override
  String get switchTo => 'Переключиться';

  @override
  String switchedTo(String name) {
    return 'Выбран сервер «$name»';
  }

  @override
  String get syncAndOffline => 'Синхронизация и офлайн-доступ';

  @override
  String get syncExplanation =>
      'Правки сначала сохраняются на устройстве и отправляются, когда сервер доступен. Перед отправкой приложение сравнивает каждое поле с версией на сервере. Если поле изменили только вы, приложение применяет правку. Изменения тегов объединяются. Если одно и то же поле изменилось и на сервере, и на устройстве, вы выбираете, какую версию сохранить. Более свежие данные на сервере не перезаписываются без подтверждения.';

  @override
  String get syncFailedShort => 'Последняя синхронизация завершилась ошибкой';

  @override
  String get syncInterval => 'Интервал синхронизации';

  @override
  String get syncNow => 'Синхронизировать сейчас';

  @override
  String get syncSettings => 'Настройки синхронизации';

  @override
  String syncStepDownload(int current, int total) {
    return 'Документы скачиваются: $current из $total…';
  }

  @override
  String get syncStepFiles => 'Обновляем файлы для офлайн-доступа…';

  @override
  String get syncStepLabels => 'Обновляем теги и корреспондентов…';

  @override
  String get syncStepMirror => 'Обновляем данные офлайн-доступа…';

  @override
  String get syncStepPush => 'Отправляем изменения…';

  @override
  String get syncedLabel => 'Синхронизировано';

  @override
  String get synchronization => 'Синхронизация';

  @override
  String get syncing => 'Синхронизируем…';

  @override
  String get systemLanguage => 'Как в системе';

  @override
  String get tabContent => 'Содержимое';

  @override
  String get tabDetails => 'Сведения';

  @override
  String get tabHistory => 'История';

  @override
  String get tabNotes => 'Заметки';

  @override
  String get tag => 'Тег';

  @override
  String get tags => 'Теги';

  @override
  String get templateDisclaimer =>
      'Это необязательные образцы. Их точность, полнота и юридическая сила не гарантируются. Для юридических вопросов обратитесь за консультацией. В каждом случае проверьте сроки и требования к оформлению, включая необходимость собственноручной подписи.';

  @override
  String get templateName => 'Название шаблона';

  @override
  String get templatePlaceholderHint => 'Указывайте значения для замены в [квадратных скобках].';

  @override
  String get testConnection => 'Проверить подключение';

  @override
  String get theme => 'Тема оформления';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeSystem => 'Как в системе';

  @override
  String get title => 'Название';

  @override
  String get titleFromFile => 'Будет взято из имени файла';

  @override
  String get tools => 'Инструменты';

  @override
  String get trash => 'Корзина';

  @override
  String get trashEmpty => 'Корзина пуста';

  @override
  String get trashEmptyMessage =>
      'Удалённые документы некоторое время хранятся на сервере, а затем удаляются навсегда.';

  @override
  String get trashUnsupported => 'На этом сервере нет корзины. Нужен Paperless-ngx 2.10 или новее.';

  @override
  String get trustCertificate => 'Доверять';

  @override
  String trustCertificateMessage(String host) {
    return 'Не удалось проверить сертификат $host. Доверяйте ему только после того, как убедитесь, что это сертификат вашего сервера, например самоподписанный. Сравните отпечаток с отпечатком сертификата на сервере.';
  }

  @override
  String get trustCertificateTitle => 'Недоверенный сертификат';

  @override
  String get trustSystemCertificates => 'Доверять системным центрам сертификации';

  @override
  String get trustSystemCertificatesOff =>
      'Принимаются только сертификаты своего центра сертификации и сертификаты с закреплённым отпечатком. При следующем подключении приложение предложит подтвердить доверие к сертификату сервера.';

  @override
  String get trustSystemCertificatesOn => 'Принимаются сертификаты общепризнанных центров сертификации.';

  @override
  String get trustedCertificates => 'Доверенные сертификаты серверов';

  @override
  String get trustedCertificatesHint =>
      'Здесь перечислены самоподписанные и другие недоверенные сертификаты, которые вы приняли. Приложение проверяет совпадение отпечатка SHA-256 с принятым сертификатом. Проверка сертификатов всегда включена.';

  @override
  String get trustedCertificatesNone => 'Нет';

  @override
  String get undo => 'Отменить';

  @override
  String get unlock => 'Разблокировать';

  @override
  String get unlockReason => 'Разблокируйте ngxMobile';

  @override
  String get untitled => 'Без названия';

  @override
  String get untitledLetter => 'Письмо без названия';

  @override
  String get upToDate => 'Установлена актуальная версия';

  @override
  String upToDateVersion(String version) {
    return 'ngxMobile $version — актуальная версия';
  }

  @override
  String updateAvailableVersion(String version) {
    return 'Доступна версия $version';
  }

  @override
  String get updateBadge => 'Обновление';

  @override
  String updateCheckFailed(String error) {
    return 'Не удалось проверить обновления: $error';
  }

  @override
  String get updateNotChecked => 'Обновления проверяются через GitHub Releases.';

  @override
  String updatedDocuments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Обновлено $count документа',
      many: 'Обновлено $count документов',
      few: 'Обновлено $count документа',
      one: 'Обновлён $count документ',
    );
    return '$_temp0';
  }

  @override
  String get upload => 'Загрузить';

  @override
  String get uploadDone => 'Готово';

  @override
  String get uploadFailed => 'Ошибка';

  @override
  String uploadFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Загрузить $count файла',
      many: 'Загрузить $count файлов',
      few: 'Загрузить $count файла',
      one: 'Загрузить $count файл',
    );
    return '$_temp0';
  }

  @override
  String get uploadOcrHint =>
      'Paperless-ngx распознаёт текст и применяет правила сопоставления на сервере. Пустые поля заполняются автоматически.';

  @override
  String get uploadProcessing => 'Сервер обрабатывает документ (OCR)…';

  @override
  String get uploadQueue => 'Очередь загрузки';

  @override
  String get uploadQueueEmpty => 'Нет загрузок';

  @override
  String get uploadQueueEmptyMessage => 'Здесь появятся загруженные документы и статус их обработки.';

  @override
  String uploadQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Началось $count загрузки',
      many: 'Началось $count загрузок',
      few: 'Начались $count загрузки',
      one: 'Началась $count загрузка',
    );
    return '$_temp0';
  }

  @override
  String uploadQueuedOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В очереди $count файла. Загрузка начнётся при подключении.',
      many: 'В очереди $count файлов. Загрузка начнётся при подключении.',
      few: 'В очереди $count файла. Загрузка начнётся при подключении.',
      one: 'В очереди $count файл. Загрузка начнётся при подключении.',
    );
    return '$_temp0';
  }

  @override
  String get uploadQueuedState => 'Ожидание';

  @override
  String uploadUploading(int percent) {
    return 'Загружаем… $percent %';
  }

  @override
  String get uploadWaitingRetry => 'Ожидание подключения';

  @override
  String get uploadsShort => 'Загрузки';

  @override
  String get useBiometrics => 'Использовать биометрию';

  @override
  String get username => 'Имя пользователя';

  @override
  String versionLabel(String version) {
    return 'Версия $version';
  }

  @override
  String get viewRelease => 'Открыть страницу выпуска';

  @override
  String get welcomeMessage => 'Войдите на свой сервер Paperless-ngx. Документы остаются на сервере и этом устройстве.';

  @override
  String get welcomeTitle => 'Подключение к Paperless-ngx';

  @override
  String get wifiOnly => 'Только по Wi-Fi';

  @override
  String get wifiOnlySubtitle =>
      'Автосинхронизация не использует мобильный трафик. Синхронизацию вручную можно запустить при любом подключении.';

  @override
  String get writeLetter => 'Написать письмо';

  @override
  String get writeLetterSubtitle => 'Напишите письмо и сохраните его в PDF';

  @override
  String get yes => 'Да';

  @override
  String get yesterday => 'вчера';

  @override
  String get yourChange => 'Ваше изменение';
}

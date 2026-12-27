///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'strings.g.dart';

// Path: <root>
class TranslationsRu with BaseTranslations<AppLocale, Translations> implements Translations {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsRu({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.ru,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <ru>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key);

	late final TranslationsRu _root = this; // ignore: unused_field

	@override 
	TranslationsRu $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsRu(meta: meta ?? this.$meta);

	// Translations
	@override String get version => '1.0.0';
	@override late final _Translations$nav$ru nav = _Translations$nav$ru._(_root);
	@override late final _Translations$navShort$ru navShort = _Translations$navShort$ru._(_root);
	@override late final _Translations$overview$ru overview = _Translations$overview$ru._(_root);
	@override late final _Translations$devices$ru devices = _Translations$devices$ru._(_root);
	@override late final _Translations$folders$ru folders = _Translations$folders$ru._(_root);
	@override late final _Translations$pair$ru pair = _Translations$pair$ru._(_root);
	@override late final _Translations$share$ru share = _Translations$share$ru._(_root);
	@override late final _Translations$activity$ru activity = _Translations$activity$ru._(_root);
	@override late final _Translations$schedule$ru schedule = _Translations$schedule$ru._(_root);
	@override late final _Translations$settings$ru settings = _Translations$settings$ru._(_root);
	@override late final _Translations$iceDialog$ru iceDialog = _Translations$iceDialog$ru._(_root);
	@override late final _Translations$addFolder$ru addFolder = _Translations$addFolder$ru._(_root);
}

// Path: nav
class _Translations$nav$ru implements Translations$nav$en {
	_Translations$nav$ru._(this._root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get overview => 'Обзор';
	@override String get devices => 'Устройства';
	@override String get folders => 'Папки';
	@override String get pair => 'Связь';
	@override String get activity => 'Журнал';
	@override String get settings => 'Настройки';
}

// Path: navShort
class _Translations$navShort$ru implements Translations$navShort$en {
	_Translations$navShort$ru._(this._root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get overview => 'Обзор';
	@override String get devices => 'Устр.';
	@override String get folders => 'Папки';
	@override String get pair => 'Связь';
	@override String get activity => 'Журнал';
	@override String get settings => 'Настр.';
}

// Path: overview
class _Translations$overview$ru implements Translations$overview$en {
	_Translations$overview$ru._(this._root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get status => 'Статус';
	@override String get allSynced => 'Всё синхронизировано';
	@override String get syncing => 'Идёт синхронизация';
	@override String folders({required Object count}) => '${count} папок';
	@override String devices({required Object count}) => '${count} устройств';
	@override String storage({required Object size}) => '${size} синхронизировано';
	@override String latestChange({required Object time}) => 'Последнее изменение ${time}';
	@override String get addFolder => 'Добавить папку';
	@override String get linkDevice => 'Связать устройство';
	@override String get syncNow => 'Синхронизировать';
	@override String get foldersTitle => 'Папки';
	@override String get recent => 'Недавно';
	@override String get allEvents => 'Все события';
	@override String get noFolders => 'Добавьте папку, чтобы синхронизировать файлы между устройствами.';
	@override String get noEvents => 'Здесь появятся последние события синхронизации.';
	@override String get onboardingHeadline => 'Два шага — и файлы поедут сами';
	@override String get onboardingBody => 'Mesh Market синхронизирует папки напрямую между вашими устройствами. Без аккаунта и без облака.';
	@override String get onboardingStep1Title => 'Свяжите второе устройство';
	@override String get onboardingStep1Body => 'Отсканируйте QR-код — это около 20 секунд';
	@override String get onboardingStep2Title => 'Добавьте папку и выберите устройства';
	@override String get onboardingStep2Body => 'Станет доступно после первого шага';
	@override String get howItWorks => 'Как это работает?';
	@override String get howItWorksBody1 => 'У Mesh Market нет собственного сервера — даже для обнаружения устройств. Файлы едут напрямую между вашими устройствами.';
	@override String get howItWorksBody2 => 'В одной сети устройства находят друг друга через mDNS. Через интернет — через BitTorrent DHT, по адресу, полученному из секрета папки. Никакого аккаунта и каталога пользователей.';
	@override String get howItWorksBody3 => 'QR-код напрямую обменивается идентичностью устройств при ручном сопряжении. Каждый файл шифруется до того, как покинет устройство.';
	@override String problemsHeadline({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: '${n} проблема требует вас',
		few: '${n} проблемы требуют вас',
		many: '${n} проблем требуют вас',
		other: '${n} проблемы требуют вас',
	);
	@override String problemsBody({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: 'Пока эта проблема не решена, синхронизация стоит. Решается одним нажатием.',
		few: 'Пока эти проблемы не решены, синхронизация стоит. Каждая решается одним нажатием.',
		many: 'Пока эти проблемы не решены, синхронизация стоит. Каждая решается одним нажатием.',
		other: 'Пока эти проблемы не решены, синхронизация стоит. Каждая решается одним нажатием.',
	);
	@override String get needsAction => 'ТРЕБУЕТСЯ ДЕЙСТВИЕ';
	@override String get problemMissingAccessTitle => 'Нет доступа к папке';
	@override String problemMissingAccessBody({required Object folder}) => '«${folder}» недоступна на этом устройстве.';
	@override String get problemUnsharedTitle => 'Не расшарена ни с одним устройством';
	@override String problemUnsharedBody({required Object folder}) => '«${folder}» пока никуда не синхронизируется.';
	@override String get problemConflictTitle => 'Конфликтующие изменения';
	@override String problemConflictBody({required Object folder}) => 'В «${folder}» есть неразрешённые конфликты.';
	@override String get grantAccess => 'Выдать доступ';
	@override String get later => 'Позже';
	@override late final _Translations$overview$grantAccessSheet$ru grantAccessSheet = _Translations$overview$grantAccessSheet$ru._(_root);
}

// Path: devices
class _Translations$devices$ru implements Translations$devices$en {
	_Translations$devices$ru._(this._root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Связанные устройства';
	@override String get linkDevice => 'Связать устройство';
	@override String get linkDeviceHint => 'QR-код, код устройства или приложите два телефона';
	@override String get thisDevice => 'Это устройство';
	@override String get online => 'В сети';
	@override String get offline => 'Не в сети';
	@override String get empty => 'Нет связанных устройств';
	@override String get emptyHint => 'Свяжите другое устройство, чтобы начать синхронизацию.';
	@override String get errorLoad => 'Не удалось загрузить данные устройства';
	@override String get errorLoadPeers => 'Не удалось загрузить связанные устройства';
	@override String get remove => 'Удалить устройство';
	@override String get storageTitle => 'Память синхронизации';
	@override String foldersCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		zero: 'Нет папок',
		one: '${n} папка',
		few: '${n} папки',
		many: '${n} папок',
		other: '${n} папок',
	);
	@override String get syncing => 'Синхронизация';
	@override String get connecting => 'Подключение';
	@override String get conflict => 'Требует внимания';
	@override String filesProgress({required Object done, required Object total}) => '${done} из ${total} файлов';
}

// Path: folders
class _Translations$folders$ru implements Translations$folders$en {
	_Translations$folders$ru._(this._root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get add => 'Добавить папку';
	@override String get storageDenied => 'Для синхронизации нужен доступ к хранилищу';
	@override String get manageAccess => 'Управление доступом';
	@override String get access => 'Доступ устройств';
	@override String accessTitle({required Object folder}) => 'Кто синхронизирует «${folder}»';
	@override String get accessHint => 'Здесь только ваши связанные устройства. Включите устройство — и папка начнёт с ним синхронизироваться.';
	@override String get done => 'Готово';
	@override String accessSummary({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		zero: 'Пока ни с кем не синхронизируется',
		one: 'Доступ: ${count} устройство',
		few: 'Доступ: ${count} устройства',
		many: 'Доступ: ${count} устройств',
		other: 'Доступ: ${count} устройств',
	);
	@override String get notShared => 'Пока ни с кем не расшарена';
	@override String get noAccess => 'Нет доступа к этой папке';
	@override String get notSharedHint => 'Пока эта папка никуда не синхронизируется.';
	@override String get chooseDevices => 'Выбрать устройства';
	@override String get localFolder => 'Локальная папка';
	@override String get localAvailable => 'Доступна';
	@override String get localMissing => 'Папка не найдена';
	@override String get noPeers => 'Свяжите устройство, чтобы делиться с ним папкой';
	@override String get empty => 'Нет общих папок';
	@override String get emptyHint => 'Добавьте папку для синхронизации между устройствами.';
	@override String get errorLoad => 'Не удалось загрузить папки';
	@override String get scanning => 'Сканирование...';
	@override String upToDate({required Object size}) => 'Актуальна · ${size}';
	@override String folderSize({required num n, required Object size}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		zero: 'Пусто',
		one: '${size}',
		few: '${size}',
		many: '${size}',
		other: '${size}',
	);
	@override String get scan => 'Сканировать';
	@override String get syncNow => 'Синхронизировать сейчас';
	@override String scanned({required Object count}) => 'Просканировано файлов: ${count}';
	@override String get alreadyAdded => 'Папка уже добавлена';
	@override String get openFolder => 'Открыть папку';
	@override String get openFailed => 'Не удалось открыть папку';
	@override String get remove => 'Удалить папку';
	@override String get sendFiles => 'Отправлять файлы';
	@override String get receiveFiles => 'Получать файлы';
	@override String get send => 'Отправлять';
	@override String get receive => 'Получать';
	@override String get remoteMissing => 'Нет на удалённом устройстве';
	@override String get syncDisabled => 'Синхронизация отключена';
	@override String get remoteAvailable => 'Доступна на удалённом';
	@override String conflicts({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: '${n} конфликт',
		few: '${n} конфликта',
		many: '${n} конфликтов',
		other: '${n} конфликта',
	);
	@override String get conflictsTitle => 'Выбрать версию';
	@override String get conflictSummary => 'Файл изменён в двух местах';
	@override String get conflictSafeHint => 'Ничего не перезаписано — обе версии сохранены, пока вы не выберете.';
	@override String get resolveAuto => 'Решить автоматически';
	@override String get resolveAutoHint => 'Оставляет более свежую версию каждого файла';
	@override String get conflictCurrent => 'Текущий';
	@override String get conflictIncoming => 'Входящий';
	@override String get conflictKeepCurrent => 'Оставить текущий';
	@override String get conflictUseIncoming => 'Принять входящий';
	@override String get conflictNoPreview => 'Текстовый предпросмотр для этого файла недоступен';
	@override String get conflictResolved => 'Конфликт разрешён';
}

// Path: pair
class _Translations$pair$ru implements Translations$pair$en {
	_Translations$pair$ru._(this._root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get easiestWay => 'САМЫЙ ПРОСТОЙ СПОСОБ';
	@override String get scanSteps => 'Откройте там Mesh Market → Устройства → Связать → Сканировать';
	@override String get farApart => 'Устройства далеко друг от друга';
	@override String get farApartHint => 'Обменяйтесь кодами устройств через интернет';
	@override String get scanQr => 'Отсканировать QR-код';
	@override String get scanQrHint => 'Использовать камеру этого устройства';
	@override String get scanHint => 'Отсканируйте этот код на другом устройстве';
	@override String get scanButton => 'Сканировать устройство';
	@override String get scanInstruction => 'Направьте камеру на QR-код другого устройства';
	@override String get toggleFlashlight => 'Включить фонарик';
	@override String get selfPairError => 'Нельзя связать устройство с самим собой';
	@override String paired({required Object name}) => 'Устройство ${name} связано';
	@override String get invalidQr => 'Этот QR-код не является кодом Mesh Market';
	@override String get nearbyTitle => 'Устройства рядом';
	@override String get nearbySearching => 'Поиск устройств в вашей сети…';
	@override String get pairAction => 'Связать';
	@override String get manualTitle => 'Ввести код вручную';
	@override String get manualHint => 'Вставьте код устройства';
	@override String get pairing => 'Связывание…';
	@override String get pairFailed => 'Не удалось связаться с устройством';
	@override String get storedLocally => 'Сохранено. Если на втором устройстве не появился запрос, проверьте интернет или NFC';
	@override String get incomingTitle => 'Запрос на связь';
	@override String incomingBody({required Object name}) => '${name} хочет связаться. Проверьте, что код совпадает на обоих устройствах.';
	@override String get verificationCode => 'Код проверки';
	@override String get accept => 'Принять';
	@override String get reject => 'Отклонить';
	@override String get codeButton => 'Связать через интернет';
	@override String get pairedDone => 'Устройство связано';
	@override String get yourCodeTitle => 'Код этого устройства';
	@override String get yourCodeHint => 'Введите его на другом устройстве для связи через интернет';
	@override String get showCode => 'Показать';
	@override String get hideCode => 'Скрыть';
	@override String get copyCode => 'Копировать';
	@override String get codeCopied => 'Код скопирован';
	@override String get remoteCodeTitle => 'Связать по коду';
	@override String get remoteCodeHint => 'Вставьте код другого устройства';
	@override String get fullscreen => 'На весь экран';
	@override String get codeEmpty => 'Введите код устройства';
	@override String get scanPaused => 'Поиск приостановлен';
	@override String get pauseScan => 'Приостановить поиск';
	@override String get resumeScan => 'Возобновить поиск';
	@override String get nfcButton => 'Удерживать для NFC-связи';
	@override String get nfcHint => 'Удерживайте на одном устройстве и приложите оба друг к другу';
	@override String get nfcWaiting => 'NFC включен, держите устройства вместе…';
	@override String get nfcFailed => 'Не удалось связать через NFC';
}

// Path: share
class _Translations$share$ru implements Translations$share$en {
	_Translations$share$ru._(this._root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get incomingTitle => 'Запрос на доступ к папке';
	@override String incomingBody({required Object name, required Object folder}) => '${name} хочет открыть вам доступ к папке «${folder}». Выберите, куда её сохранить.';
	@override String get choose => 'Выбрать папку';
	@override String get accept => 'Принять';
	@override String get reject => 'Отклонить';
	@override String accepted({required Object folder}) => 'Папка «${folder}» добавлена';
	@override String get declined => 'Запрос отклонён';
}

// Path: activity
class _Translations$activity$ru implements Translations$activity$en {
	_Translations$activity$ru._(this._root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get filterAll => 'Все';
	@override String get filterTransfers => 'Передачи';
	@override String get filterConnections => 'Подключения';
	@override String get filterProblems => 'Проблемы';
	@override String get today => 'СЕГОДНЯ';
	@override String syncedToday({required Object bytes}) => 'Синхронизировано сегодня: ${bytes}';
	@override String get upToDate => 'Все устройства актуальны';
	@override String get remove => 'Удалить запись';
	@override String get empty => 'Ничего не синхронизируется';
	@override String get emptyHint => 'Передачи и конфликты будут отображаться здесь по мере возникновения.';
	@override String get liveTitle => 'Сейчас идёт';
	@override String get you => 'Это устройство';
	@override String get liveTransferring => 'Передача';
	@override String get liveComplete => 'Все файлы синхронизированы';
	@override String get livePreparing => 'Подготовка';
	@override String liveFiles({required Object done, required Object total}) => '${done} из ${total} файлов';
	@override String get options => 'Действия';
	@override String get actionReconnect => 'Переподключиться';
	@override String get actionResolve => 'Разрешить конфликт';
	@override String get actionReveal => 'Показать в папке';
	@override String get revealFailed => 'Не удалось открыть папку';
	@override String get eventConnecting => 'Подключение';
	@override String get eventConnected => 'Подключено';
	@override String get eventDisconnected => 'Отключено';
	@override String get eventReceived => 'Получен файл';
	@override String get eventConflict => 'Конфликт синхронизации';
	@override String get transportTcp => 'Прямой TCP';
	@override String get transportLan => 'Локальная сеть';
	@override String get transportBluetooth => 'Bluetooth';
	@override String get transportWifiDirect => 'Wi-Fi Direct';
	@override String get transportMultipeer => 'Multipeer';
	@override String get transportWifiAware => 'Wi-Fi Aware';
}

// Path: schedule
class _Translations$schedule$ru implements Translations$schedule$en {
	_Translations$schedule$ru._(this._root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Синхронизация';
	@override String get syncNow => 'Синхронизировать сейчас';
	@override String get syncNowHint => 'Включить синхронизацию немедленно, пока не выключите';
	@override String get scheduleTitle => 'Расписание';
	@override String get scheduleHint => 'Синхронизировать только в заданные дни и окна времени';
	@override String get window => 'Окно синхронизации';
	@override String minutes({required Object n}) => '${n} мин';
	@override String get timesTitle => 'Время запуска';
	@override String get addTime => 'Добавить время';
	@override String get active => 'Идёт синхронизация';
	@override String get paused => 'На паузе';
	@override String get alwaysTitle => 'Синхронизировать постоянно';
	@override String get alwaysHint => 'Рекомендуется. Изменения уезжают сразу.';
	@override String get orOnSchedule => 'ИЛИ ПО РАСПИСАНИЮ';
	@override String get onlySelectedDays => 'Только в выбранные дни';
	@override String get onlySelectedDaysHint => 'Чтобы экономить батарею и мобильный трафик';
	@override String get weekdayMon => 'Пн';
	@override String get weekdayTue => 'Вт';
	@override String get weekdayWed => 'Ср';
	@override String get weekdayThu => 'Чт';
	@override String get weekdayFri => 'Пт';
	@override String get weekdaySat => 'Сб';
	@override String get weekdaySun => 'Вс';
	@override String durationLabel({required Object min}) => 'на ${min}';
	@override String get backgroundTitle => 'Синхронизировать в фоне';
	@override String get backgroundHint => 'Даже когда приложение закрыто';
}

// Path: settings
class _Translations$settings$ru implements Translations$settings$en {
	_Translations$settings$ru._(this._root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get appearanceSubtitle => 'Тема, цвет и язык';
	@override String get syncTitle => 'Синхронизация';
	@override String get syncSubtitle => 'Всегда или по расписанию';
	@override String get discoverySubtitle => 'Wi-Fi, интернет, Bluetooth';
	@override String get logsSubtitle => 'Файл логов и история';
	@override String get signalingSubtitle => 'Ретрансляция через STUN / TURN';
	@override String get privacySubtitle => 'Разрешения, шифрование, ключ устройства';
	@override String get advanced => 'Расширенные';
	@override String get advancedBadge => 'ДЛЯ ОПЫТНЫХ';
	@override String get advancedSubtitle => 'DHT, STUN / TURN, hole punching';
	@override String get advancedSectionTitle => 'РАСШИРЕННЫЕ';
	@override String get expand => 'Развернуть';
	@override String get collapse => 'Свернуть';
	@override String get privacy => 'Приватность и доступ к папкам';
	@override String get privacyPermissionsTitle => 'ДОСТУП К ПАПКАМ';
	@override String get privacyGranted => 'Папка доступна';
	@override String get privacyNeeded => 'Папка недоступна';
	@override String get privacyAllGranted => 'Все ваши папки доступны на этом устройстве.';
	@override String get privacyAndroidScopeHint => 'На Android доступ «Все файлы» выдаётся приложению целиком. Отозвать его можно в системных настройках, а отдельную папку — убрать из синхронизации в Mesh Market.';
	@override String privacyBanner({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: '${n} папка без доступа',
		few: '${n} папки без доступа',
		many: '${n} папок без доступа',
		other: '${n} папки без доступа',
	);
	@override String get privacyEncryptionTitle => 'Файлы шифруются до отправки';
	@override String get privacyEncryptionBody => 'Каждый файл запечатывается под ключом вашей папки перед тем, как покинуть это устройство.';
	@override String get privacyKeyTitle => 'Ключ этого устройства';
	@override String get privacyCopyKey => 'Копировать';
	@override String get privacyKeyCopied => 'Ключ скопирован';
	@override String get appearance => 'Внешний вид';
	@override String get themeSystem => 'Системная';
	@override String get themeLight => 'Светлая';
	@override String get themeDark => 'Тёмная';
	@override String get themeSystemHint => 'Системная: следует настройке устройства.';
	@override String get themeLightHint => 'Светлая: всегда светлая тема.';
	@override String get themeDarkHint => 'Тёмная: всегда тёмная тема.';
	@override String get languageTitle => 'Язык';
	@override String get languageSubtitle => 'Язык интерфейса';
	@override String get languageEnglish => 'English';
	@override String get languageRussian => 'Русский';
	@override String get discovery => 'Как устройства находят друг друга';
	@override String get lanTitle => 'Локальная сеть (mDNS)';
	@override String get lanSubtitle => 'Найти устройства в одной сети';
	@override String get dhtTitle => 'Интернет (DHT)';
	@override String get dhtSubtitle => 'Найти устройства через интернет';
	@override String get portMappingTitle => 'Проброс портов роутера';
	@override String get portMappingSubtitle => 'Открыть путь через роутер (UPnP, NAT-PMP, PCP)';
	@override String get peerRelayTitle => 'Ретрансляция через устройства';
	@override String get peerRelaySubtitle => 'Связь через другое ваше устройство, если прямая не удалась';
	@override String get holePunchTitle => 'Пробивка NAT';
	@override String get holePunchSubtitle => 'Прямое P2P-соединение по UDP через NAT, без ретранслятора';
	@override String get bluetoothTitle => 'Bluetooth';
	@override String get bluetoothSubtitle => 'Использовать Bluetooth рядом, если сеть недоступна';
	@override String get offlineTransports => 'Офлайн-транспорты';
	@override String get wifiDirectTitle => 'Wi-Fi Direct';
	@override String get wifiDirectSubtitle => 'Быстрая связь по Wi-Fi без точки доступа';
	@override String get multipeerTitle => 'Multipeer';
	@override String get multipeerSubtitle => 'Связь Apple по Wi-Fi и Bluetooth';
	@override String get wifiAwareTitle => 'Wi-Fi Aware';
	@override String get wifiAwareSubtitle => 'Обнаружение и передача без сервера';
	@override String get hotspotTitle => 'Локальная точка доступа';
	@override String get hotspotSubtitle => 'Поднять точку доступа, чтобы устройства подключились офлайн';
	@override String get hotspotCreate => 'Создать точку доступа';
	@override String get hotspotStop => 'Остановить точку доступа';
	@override String hotspotActive({required Object ssid}) => 'Точка доступа активна — ${ssid}';
	@override String hotspotPassword({required Object password}) => 'Пароль: ${password}';
	@override String get hotspotFailed => 'Не удалось запустить точку доступа';
	@override String get nfcTitle => 'Связь по NFC';
	@override String get nfcSubtitle => 'Поднесите два устройства друг к другу для связи';
	@override String get backgroundTitle => 'Синхронизация в фоне';
	@override String get backgroundSubtitle => 'Продолжать синхронизацию при свернутом приложении';
	@override String get logsTitle => 'Логи активности';
	@override String get logPath => 'Файл логов';
	@override String get changeLogPath => 'Изменить путь';
	@override String get openLogLocation => 'Открыть в проводнике';
	@override String get clearLogs => 'Очистить логи';
	@override String get logPathChanged => 'Путь к логам обновлён';
	@override String get logsCleared => 'Логи очищены';
	@override String get logOpenFailed => 'Не удалось открыть расположение логов';
	@override String get signaling => 'Сигналинг (STUN / TURN)';
	@override String get defaultStun => 'Используется STUN-сервер по умолчанию';
	@override String get addServer => 'Добавить сервер';
}

// Path: iceDialog
class _Translations$iceDialog$ru implements Translations$iceDialog$en {
	_Translations$iceDialog$ru._(this._root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'STUN / TURN сервер';
	@override String get url => 'URL';
	@override String get urlHint => 'stun:host:3478';
	@override String get username => 'Имя пользователя (TURN)';
	@override String get credential => 'Пароль (TURN)';
	@override String get cancel => 'Отмена';
	@override String get add => 'Добавить';
}

// Path: addFolder
class _Translations$addFolder$ru implements Translations$addFolder$en {
	_Translations$addFolder$ru._(this._root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Добавить папку';
	@override String get folderStep => 'КАКАЯ ПАПКА';
	@override String get devicesStep => 'КТО ЕЁ СИНХРОНИЗИРУЕТ';
	@override String get accessRequiredHint => 'Без хотя бы одного устройства папка никуда синхронизироваться не будет.';
	@override String get advanced => 'Расширенные';
	@override String get advancedHint => 'Folder ID — сгенерирован из названия';
	@override String get createAndSync => 'Добавить и начать синхронизацию';
	@override String get change => 'Изменить';
	@override String get nameLabel => 'Название папки';
	@override String get nameHint => 'например, Фото';
	@override String get idLabel => 'Folder ID';
	@override String get idHint => 'foto';
	@override String get idInfo => 'Что это?';
	@override String get idInfoTitle => 'Folder ID';
	@override String get idInfoBody => 'Folder ID — это то, по чему ваши устройства понимают, что это одна и та же папка. Устройства с одинаковым ID считают её общей, а не создают дубликат. Он формируется из названия папки — назовите папку одинаково на каждом устройстве, и ID совпадут автоматически. Можно изменить и вручную. Само соединение устройств по-прежнему идёт через сопряжение (QR); ID не является паролем.';
	@override String get idTaken => 'Папка с таким ID уже существует';
	@override String get pathTaken => 'Эта папка уже добавлена';
	@override String get access => 'Доступ устройств';
	@override String get accessHint => 'Выберите, какие сопряжённые устройства могут синхронизировать папку';
	@override String get noPeers => 'Сначала сопрягите устройство, чтобы поделиться папкой';
	@override String get send => 'Отправлять файлы';
	@override String get receive => 'Получать файлы';
	@override String get create => 'Добавить папку';
	@override String get gotIt => 'Понятно';
}

// Path: overview.grantAccessSheet
class _Translations$overview$grantAccessSheet$ru implements Translations$overview$grantAccessSheet$en {
	_Translations$overview$grantAccessSheet$ru._(this._root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Разрешить доступ к файлам';
	@override String body({required Object folder}) => 'Android требует одно разрешение, чтобы Mesh Market мог читать и записывать файлы на этом устройстве. Включите его — и мы снова проверим «${folder}».';
	@override String get step1 => 'Mesh Market запросит у системы разрешение на управление файлами на этом устройстве.';
	@override String get step2 => 'Затем мы ещё раз проверим эту папку:';
	@override String get step3 => 'Подтвердите на системном экране и вернитесь сюда.';
	@override String get notNow => 'Не сейчас';
	@override String get openSettings => 'Включить доступ';
	@override String stillMissing({required Object folder}) => '«${folder}» всё ещё недоступна — проверьте, что папка существует на этом устройстве.';
	@override String get granted => 'Доступ разрешён';
}

/// The flat map containing all translations for locale <ru>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsRu {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'version' => '1.0.0',
			'nav.overview' => 'Обзор',
			'nav.devices' => 'Устройства',
			'nav.folders' => 'Папки',
			'nav.pair' => 'Связь',
			'nav.activity' => 'Журнал',
			'nav.settings' => 'Настройки',
			'navShort.overview' => 'Обзор',
			'navShort.devices' => 'Устр.',
			'navShort.folders' => 'Папки',
			'navShort.pair' => 'Связь',
			'navShort.activity' => 'Журнал',
			'navShort.settings' => 'Настр.',
			'overview.status' => 'Статус',
			'overview.allSynced' => 'Всё синхронизировано',
			'overview.syncing' => 'Идёт синхронизация',
			'overview.folders' => ({required Object count}) => '${count} папок',
			'overview.devices' => ({required Object count}) => '${count} устройств',
			'overview.storage' => ({required Object size}) => '${size} синхронизировано',
			'overview.latestChange' => ({required Object time}) => 'Последнее изменение ${time}',
			'overview.addFolder' => 'Добавить папку',
			'overview.linkDevice' => 'Связать устройство',
			'overview.syncNow' => 'Синхронизировать',
			'overview.foldersTitle' => 'Папки',
			'overview.recent' => 'Недавно',
			'overview.allEvents' => 'Все события',
			'overview.noFolders' => 'Добавьте папку, чтобы синхронизировать файлы между устройствами.',
			'overview.noEvents' => 'Здесь появятся последние события синхронизации.',
			'overview.onboardingHeadline' => 'Два шага — и файлы поедут сами',
			'overview.onboardingBody' => 'Mesh Market синхронизирует папки напрямую между вашими устройствами. Без аккаунта и без облака.',
			'overview.onboardingStep1Title' => 'Свяжите второе устройство',
			'overview.onboardingStep1Body' => 'Отсканируйте QR-код — это около 20 секунд',
			'overview.onboardingStep2Title' => 'Добавьте папку и выберите устройства',
			'overview.onboardingStep2Body' => 'Станет доступно после первого шага',
			'overview.howItWorks' => 'Как это работает?',
			'overview.howItWorksBody1' => 'У Mesh Market нет собственного сервера — даже для обнаружения устройств. Файлы едут напрямую между вашими устройствами.',
			'overview.howItWorksBody2' => 'В одной сети устройства находят друг друга через mDNS. Через интернет — через BitTorrent DHT, по адресу, полученному из секрета папки. Никакого аккаунта и каталога пользователей.',
			'overview.howItWorksBody3' => 'QR-код напрямую обменивается идентичностью устройств при ручном сопряжении. Каждый файл шифруется до того, как покинет устройство.',
			'overview.problemsHeadline' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: '${n} проблема требует вас', few: '${n} проблемы требуют вас', many: '${n} проблем требуют вас', other: '${n} проблемы требуют вас', ), 
			'overview.problemsBody' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: 'Пока эта проблема не решена, синхронизация стоит. Решается одним нажатием.', few: 'Пока эти проблемы не решены, синхронизация стоит. Каждая решается одним нажатием.', many: 'Пока эти проблемы не решены, синхронизация стоит. Каждая решается одним нажатием.', other: 'Пока эти проблемы не решены, синхронизация стоит. Каждая решается одним нажатием.', ), 
			'overview.needsAction' => 'ТРЕБУЕТСЯ ДЕЙСТВИЕ',
			'overview.problemMissingAccessTitle' => 'Нет доступа к папке',
			'overview.problemMissingAccessBody' => ({required Object folder}) => '«${folder}» недоступна на этом устройстве.',
			'overview.problemUnsharedTitle' => 'Не расшарена ни с одним устройством',
			'overview.problemUnsharedBody' => ({required Object folder}) => '«${folder}» пока никуда не синхронизируется.',
			'overview.problemConflictTitle' => 'Конфликтующие изменения',
			'overview.problemConflictBody' => ({required Object folder}) => 'В «${folder}» есть неразрешённые конфликты.',
			'overview.grantAccess' => 'Выдать доступ',
			'overview.later' => 'Позже',
			'overview.grantAccessSheet.title' => 'Разрешить доступ к файлам',
			'overview.grantAccessSheet.body' => ({required Object folder}) => 'Android требует одно разрешение, чтобы Mesh Market мог читать и записывать файлы на этом устройстве. Включите его — и мы снова проверим «${folder}».',
			'overview.grantAccessSheet.step1' => 'Mesh Market запросит у системы разрешение на управление файлами на этом устройстве.',
			'overview.grantAccessSheet.step2' => 'Затем мы ещё раз проверим эту папку:',
			'overview.grantAccessSheet.step3' => 'Подтвердите на системном экране и вернитесь сюда.',
			'overview.grantAccessSheet.notNow' => 'Не сейчас',
			'overview.grantAccessSheet.openSettings' => 'Включить доступ',
			'overview.grantAccessSheet.stillMissing' => ({required Object folder}) => '«${folder}» всё ещё недоступна — проверьте, что папка существует на этом устройстве.',
			'overview.grantAccessSheet.granted' => 'Доступ разрешён',
			'devices.title' => 'Связанные устройства',
			'devices.linkDevice' => 'Связать устройство',
			'devices.linkDeviceHint' => 'QR-код, код устройства или приложите два телефона',
			'devices.thisDevice' => 'Это устройство',
			'devices.online' => 'В сети',
			'devices.offline' => 'Не в сети',
			'devices.empty' => 'Нет связанных устройств',
			'devices.emptyHint' => 'Свяжите другое устройство, чтобы начать синхронизацию.',
			'devices.errorLoad' => 'Не удалось загрузить данные устройства',
			'devices.errorLoadPeers' => 'Не удалось загрузить связанные устройства',
			'devices.remove' => 'Удалить устройство',
			'devices.storageTitle' => 'Память синхронизации',
			'devices.foldersCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, zero: 'Нет папок', one: '${n} папка', few: '${n} папки', many: '${n} папок', other: '${n} папок', ), 
			'devices.syncing' => 'Синхронизация',
			'devices.connecting' => 'Подключение',
			'devices.conflict' => 'Требует внимания',
			'devices.filesProgress' => ({required Object done, required Object total}) => '${done} из ${total} файлов',
			'folders.add' => 'Добавить папку',
			'folders.storageDenied' => 'Для синхронизации нужен доступ к хранилищу',
			'folders.manageAccess' => 'Управление доступом',
			'folders.access' => 'Доступ устройств',
			'folders.accessTitle' => ({required Object folder}) => 'Кто синхронизирует «${folder}»',
			'folders.accessHint' => 'Здесь только ваши связанные устройства. Включите устройство — и папка начнёт с ним синхронизироваться.',
			'folders.done' => 'Готово',
			'folders.accessSummary' => ({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, zero: 'Пока ни с кем не синхронизируется', one: 'Доступ: ${count} устройство', few: 'Доступ: ${count} устройства', many: 'Доступ: ${count} устройств', other: 'Доступ: ${count} устройств', ), 
			'folders.notShared' => 'Пока ни с кем не расшарена',
			'folders.noAccess' => 'Нет доступа к этой папке',
			'folders.notSharedHint' => 'Пока эта папка никуда не синхронизируется.',
			'folders.chooseDevices' => 'Выбрать устройства',
			'folders.localFolder' => 'Локальная папка',
			'folders.localAvailable' => 'Доступна',
			'folders.localMissing' => 'Папка не найдена',
			'folders.noPeers' => 'Свяжите устройство, чтобы делиться с ним папкой',
			'folders.empty' => 'Нет общих папок',
			'folders.emptyHint' => 'Добавьте папку для синхронизации между устройствами.',
			'folders.errorLoad' => 'Не удалось загрузить папки',
			'folders.scanning' => 'Сканирование...',
			'folders.upToDate' => ({required Object size}) => 'Актуальна · ${size}',
			'folders.folderSize' => ({required num n, required Object size}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, zero: 'Пусто', one: '${size}', few: '${size}', many: '${size}', other: '${size}', ), 
			'folders.scan' => 'Сканировать',
			'folders.syncNow' => 'Синхронизировать сейчас',
			'folders.scanned' => ({required Object count}) => 'Просканировано файлов: ${count}',
			'folders.alreadyAdded' => 'Папка уже добавлена',
			'folders.openFolder' => 'Открыть папку',
			'folders.openFailed' => 'Не удалось открыть папку',
			'folders.remove' => 'Удалить папку',
			'folders.sendFiles' => 'Отправлять файлы',
			'folders.receiveFiles' => 'Получать файлы',
			'folders.send' => 'Отправлять',
			'folders.receive' => 'Получать',
			'folders.remoteMissing' => 'Нет на удалённом устройстве',
			'folders.syncDisabled' => 'Синхронизация отключена',
			'folders.remoteAvailable' => 'Доступна на удалённом',
			'folders.conflicts' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: '${n} конфликт', few: '${n} конфликта', many: '${n} конфликтов', other: '${n} конфликта', ), 
			'folders.conflictsTitle' => 'Выбрать версию',
			'folders.conflictSummary' => 'Файл изменён в двух местах',
			'folders.conflictSafeHint' => 'Ничего не перезаписано — обе версии сохранены, пока вы не выберете.',
			'folders.resolveAuto' => 'Решить автоматически',
			'folders.resolveAutoHint' => 'Оставляет более свежую версию каждого файла',
			'folders.conflictCurrent' => 'Текущий',
			'folders.conflictIncoming' => 'Входящий',
			'folders.conflictKeepCurrent' => 'Оставить текущий',
			'folders.conflictUseIncoming' => 'Принять входящий',
			'folders.conflictNoPreview' => 'Текстовый предпросмотр для этого файла недоступен',
			'folders.conflictResolved' => 'Конфликт разрешён',
			'pair.easiestWay' => 'САМЫЙ ПРОСТОЙ СПОСОБ',
			'pair.scanSteps' => 'Откройте там Mesh Market → Устройства → Связать → Сканировать',
			'pair.farApart' => 'Устройства далеко друг от друга',
			'pair.farApartHint' => 'Обменяйтесь кодами устройств через интернет',
			'pair.scanQr' => 'Отсканировать QR-код',
			'pair.scanQrHint' => 'Использовать камеру этого устройства',
			'pair.scanHint' => 'Отсканируйте этот код на другом устройстве',
			'pair.scanButton' => 'Сканировать устройство',
			'pair.scanInstruction' => 'Направьте камеру на QR-код другого устройства',
			'pair.toggleFlashlight' => 'Включить фонарик',
			'pair.selfPairError' => 'Нельзя связать устройство с самим собой',
			'pair.paired' => ({required Object name}) => 'Устройство ${name} связано',
			'pair.invalidQr' => 'Этот QR-код не является кодом Mesh Market',
			'pair.nearbyTitle' => 'Устройства рядом',
			'pair.nearbySearching' => 'Поиск устройств в вашей сети…',
			'pair.pairAction' => 'Связать',
			'pair.manualTitle' => 'Ввести код вручную',
			'pair.manualHint' => 'Вставьте код устройства',
			'pair.pairing' => 'Связывание…',
			'pair.pairFailed' => 'Не удалось связаться с устройством',
			'pair.storedLocally' => 'Сохранено. Если на втором устройстве не появился запрос, проверьте интернет или NFC',
			'pair.incomingTitle' => 'Запрос на связь',
			'pair.incomingBody' => ({required Object name}) => '${name} хочет связаться. Проверьте, что код совпадает на обоих устройствах.',
			'pair.verificationCode' => 'Код проверки',
			'pair.accept' => 'Принять',
			'pair.reject' => 'Отклонить',
			'pair.codeButton' => 'Связать через интернет',
			'pair.pairedDone' => 'Устройство связано',
			'pair.yourCodeTitle' => 'Код этого устройства',
			'pair.yourCodeHint' => 'Введите его на другом устройстве для связи через интернет',
			'pair.showCode' => 'Показать',
			'pair.hideCode' => 'Скрыть',
			'pair.copyCode' => 'Копировать',
			'pair.codeCopied' => 'Код скопирован',
			'pair.remoteCodeTitle' => 'Связать по коду',
			'pair.remoteCodeHint' => 'Вставьте код другого устройства',
			'pair.fullscreen' => 'На весь экран',
			'pair.codeEmpty' => 'Введите код устройства',
			'pair.scanPaused' => 'Поиск приостановлен',
			'pair.pauseScan' => 'Приостановить поиск',
			'pair.resumeScan' => 'Возобновить поиск',
			'pair.nfcButton' => 'Удерживать для NFC-связи',
			'pair.nfcHint' => 'Удерживайте на одном устройстве и приложите оба друг к другу',
			'pair.nfcWaiting' => 'NFC включен, держите устройства вместе…',
			'pair.nfcFailed' => 'Не удалось связать через NFC',
			'share.incomingTitle' => 'Запрос на доступ к папке',
			'share.incomingBody' => ({required Object name, required Object folder}) => '${name} хочет открыть вам доступ к папке «${folder}». Выберите, куда её сохранить.',
			'share.choose' => 'Выбрать папку',
			'share.accept' => 'Принять',
			'share.reject' => 'Отклонить',
			'share.accepted' => ({required Object folder}) => 'Папка «${folder}» добавлена',
			'share.declined' => 'Запрос отклонён',
			'activity.filterAll' => 'Все',
			'activity.filterTransfers' => 'Передачи',
			'activity.filterConnections' => 'Подключения',
			'activity.filterProblems' => 'Проблемы',
			'activity.today' => 'СЕГОДНЯ',
			'activity.syncedToday' => ({required Object bytes}) => 'Синхронизировано сегодня: ${bytes}',
			'activity.upToDate' => 'Все устройства актуальны',
			'activity.remove' => 'Удалить запись',
			'activity.empty' => 'Ничего не синхронизируется',
			'activity.emptyHint' => 'Передачи и конфликты будут отображаться здесь по мере возникновения.',
			'activity.liveTitle' => 'Сейчас идёт',
			'activity.you' => 'Это устройство',
			'activity.liveTransferring' => 'Передача',
			'activity.liveComplete' => 'Все файлы синхронизированы',
			'activity.livePreparing' => 'Подготовка',
			'activity.liveFiles' => ({required Object done, required Object total}) => '${done} из ${total} файлов',
			'activity.options' => 'Действия',
			'activity.actionReconnect' => 'Переподключиться',
			'activity.actionResolve' => 'Разрешить конфликт',
			'activity.actionReveal' => 'Показать в папке',
			'activity.revealFailed' => 'Не удалось открыть папку',
			'activity.eventConnecting' => 'Подключение',
			'activity.eventConnected' => 'Подключено',
			'activity.eventDisconnected' => 'Отключено',
			'activity.eventReceived' => 'Получен файл',
			'activity.eventConflict' => 'Конфликт синхронизации',
			'activity.transportTcp' => 'Прямой TCP',
			'activity.transportLan' => 'Локальная сеть',
			'activity.transportBluetooth' => 'Bluetooth',
			'activity.transportWifiDirect' => 'Wi-Fi Direct',
			'activity.transportMultipeer' => 'Multipeer',
			'activity.transportWifiAware' => 'Wi-Fi Aware',
			'schedule.title' => 'Синхронизация',
			'schedule.syncNow' => 'Синхронизировать сейчас',
			'schedule.syncNowHint' => 'Включить синхронизацию немедленно, пока не выключите',
			'schedule.scheduleTitle' => 'Расписание',
			'schedule.scheduleHint' => 'Синхронизировать только в заданные дни и окна времени',
			'schedule.window' => 'Окно синхронизации',
			'schedule.minutes' => ({required Object n}) => '${n} мин',
			'schedule.timesTitle' => 'Время запуска',
			'schedule.addTime' => 'Добавить время',
			'schedule.active' => 'Идёт синхронизация',
			'schedule.paused' => 'На паузе',
			'schedule.alwaysTitle' => 'Синхронизировать постоянно',
			'schedule.alwaysHint' => 'Рекомендуется. Изменения уезжают сразу.',
			'schedule.orOnSchedule' => 'ИЛИ ПО РАСПИСАНИЮ',
			'schedule.onlySelectedDays' => 'Только в выбранные дни',
			'schedule.onlySelectedDaysHint' => 'Чтобы экономить батарею и мобильный трафик',
			'schedule.weekdayMon' => 'Пн',
			'schedule.weekdayTue' => 'Вт',
			'schedule.weekdayWed' => 'Ср',
			'schedule.weekdayThu' => 'Чт',
			'schedule.weekdayFri' => 'Пт',
			'schedule.weekdaySat' => 'Сб',
			'schedule.weekdaySun' => 'Вс',
			'schedule.durationLabel' => ({required Object min}) => 'на ${min}',
			'schedule.backgroundTitle' => 'Синхронизировать в фоне',
			'schedule.backgroundHint' => 'Даже когда приложение закрыто',
			'settings.appearanceSubtitle' => 'Тема, цвет и язык',
			'settings.syncTitle' => 'Синхронизация',
			'settings.syncSubtitle' => 'Всегда или по расписанию',
			'settings.discoverySubtitle' => 'Wi-Fi, интернет, Bluetooth',
			'settings.logsSubtitle' => 'Файл логов и история',
			'settings.signalingSubtitle' => 'Ретрансляция через STUN / TURN',
			'settings.privacySubtitle' => 'Разрешения, шифрование, ключ устройства',
			'settings.advanced' => 'Расширенные',
			'settings.advancedBadge' => 'ДЛЯ ОПЫТНЫХ',
			'settings.advancedSubtitle' => 'DHT, STUN / TURN, hole punching',
			'settings.advancedSectionTitle' => 'РАСШИРЕННЫЕ',
			'settings.expand' => 'Развернуть',
			'settings.collapse' => 'Свернуть',
			'settings.privacy' => 'Приватность и доступ к папкам',
			'settings.privacyPermissionsTitle' => 'ДОСТУП К ПАПКАМ',
			'settings.privacyGranted' => 'Папка доступна',
			'settings.privacyNeeded' => 'Папка недоступна',
			'settings.privacyAllGranted' => 'Все ваши папки доступны на этом устройстве.',
			'settings.privacyAndroidScopeHint' => 'На Android доступ «Все файлы» выдаётся приложению целиком. Отозвать его можно в системных настройках, а отдельную папку — убрать из синхронизации в Mesh Market.',
			'settings.privacyBanner' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: '${n} папка без доступа', few: '${n} папки без доступа', many: '${n} папок без доступа', other: '${n} папки без доступа', ), 
			'settings.privacyEncryptionTitle' => 'Файлы шифруются до отправки',
			'settings.privacyEncryptionBody' => 'Каждый файл запечатывается под ключом вашей папки перед тем, как покинуть это устройство.',
			'settings.privacyKeyTitle' => 'Ключ этого устройства',
			'settings.privacyCopyKey' => 'Копировать',
			'settings.privacyKeyCopied' => 'Ключ скопирован',
			'settings.appearance' => 'Внешний вид',
			'settings.themeSystem' => 'Системная',
			'settings.themeLight' => 'Светлая',
			'settings.themeDark' => 'Тёмная',
			'settings.themeSystemHint' => 'Системная: следует настройке устройства.',
			'settings.themeLightHint' => 'Светлая: всегда светлая тема.',
			'settings.themeDarkHint' => 'Тёмная: всегда тёмная тема.',
			'settings.languageTitle' => 'Язык',
			'settings.languageSubtitle' => 'Язык интерфейса',
			'settings.languageEnglish' => 'English',
			'settings.languageRussian' => 'Русский',
			'settings.discovery' => 'Как устройства находят друг друга',
			'settings.lanTitle' => 'Локальная сеть (mDNS)',
			'settings.lanSubtitle' => 'Найти устройства в одной сети',
			'settings.dhtTitle' => 'Интернет (DHT)',
			'settings.dhtSubtitle' => 'Найти устройства через интернет',
			'settings.portMappingTitle' => 'Проброс портов роутера',
			'settings.portMappingSubtitle' => 'Открыть путь через роутер (UPnP, NAT-PMP, PCP)',
			'settings.peerRelayTitle' => 'Ретрансляция через устройства',
			'settings.peerRelaySubtitle' => 'Связь через другое ваше устройство, если прямая не удалась',
			'settings.holePunchTitle' => 'Пробивка NAT',
			'settings.holePunchSubtitle' => 'Прямое P2P-соединение по UDP через NAT, без ретранслятора',
			'settings.bluetoothTitle' => 'Bluetooth',
			'settings.bluetoothSubtitle' => 'Использовать Bluetooth рядом, если сеть недоступна',
			'settings.offlineTransports' => 'Офлайн-транспорты',
			'settings.wifiDirectTitle' => 'Wi-Fi Direct',
			'settings.wifiDirectSubtitle' => 'Быстрая связь по Wi-Fi без точки доступа',
			'settings.multipeerTitle' => 'Multipeer',
			'settings.multipeerSubtitle' => 'Связь Apple по Wi-Fi и Bluetooth',
			'settings.wifiAwareTitle' => 'Wi-Fi Aware',
			'settings.wifiAwareSubtitle' => 'Обнаружение и передача без сервера',
			'settings.hotspotTitle' => 'Локальная точка доступа',
			'settings.hotspotSubtitle' => 'Поднять точку доступа, чтобы устройства подключились офлайн',
			'settings.hotspotCreate' => 'Создать точку доступа',
			'settings.hotspotStop' => 'Остановить точку доступа',
			'settings.hotspotActive' => ({required Object ssid}) => 'Точка доступа активна — ${ssid}',
			'settings.hotspotPassword' => ({required Object password}) => 'Пароль: ${password}',
			'settings.hotspotFailed' => 'Не удалось запустить точку доступа',
			'settings.nfcTitle' => 'Связь по NFC',
			'settings.nfcSubtitle' => 'Поднесите два устройства друг к другу для связи',
			'settings.backgroundTitle' => 'Синхронизация в фоне',
			'settings.backgroundSubtitle' => 'Продолжать синхронизацию при свернутом приложении',
			'settings.logsTitle' => 'Логи активности',
			'settings.logPath' => 'Файл логов',
			'settings.changeLogPath' => 'Изменить путь',
			'settings.openLogLocation' => 'Открыть в проводнике',
			'settings.clearLogs' => 'Очистить логи',
			'settings.logPathChanged' => 'Путь к логам обновлён',
			'settings.logsCleared' => 'Логи очищены',
			'settings.logOpenFailed' => 'Не удалось открыть расположение логов',
			'settings.signaling' => 'Сигналинг (STUN / TURN)',
			'settings.defaultStun' => 'Используется STUN-сервер по умолчанию',
			'settings.addServer' => 'Добавить сервер',
			'iceDialog.title' => 'STUN / TURN сервер',
			'iceDialog.url' => 'URL',
			'iceDialog.urlHint' => 'stun:host:3478',
			'iceDialog.username' => 'Имя пользователя (TURN)',
			'iceDialog.credential' => 'Пароль (TURN)',
			'iceDialog.cancel' => 'Отмена',
			'iceDialog.add' => 'Добавить',
			'addFolder.title' => 'Добавить папку',
			'addFolder.folderStep' => 'КАКАЯ ПАПКА',
			'addFolder.devicesStep' => 'КТО ЕЁ СИНХРОНИЗИРУЕТ',
			'addFolder.accessRequiredHint' => 'Без хотя бы одного устройства папка никуда синхронизироваться не будет.',
			'addFolder.advanced' => 'Расширенные',
			'addFolder.advancedHint' => 'Folder ID — сгенерирован из названия',
			'addFolder.createAndSync' => 'Добавить и начать синхронизацию',
			'addFolder.change' => 'Изменить',
			'addFolder.nameLabel' => 'Название папки',
			'addFolder.nameHint' => 'например, Фото',
			'addFolder.idLabel' => 'Folder ID',
			'addFolder.idHint' => 'foto',
			'addFolder.idInfo' => 'Что это?',
			'addFolder.idInfoTitle' => 'Folder ID',
			'addFolder.idInfoBody' => 'Folder ID — это то, по чему ваши устройства понимают, что это одна и та же папка. Устройства с одинаковым ID считают её общей, а не создают дубликат. Он формируется из названия папки — назовите папку одинаково на каждом устройстве, и ID совпадут автоматически. Можно изменить и вручную. Само соединение устройств по-прежнему идёт через сопряжение (QR); ID не является паролем.',
			'addFolder.idTaken' => 'Папка с таким ID уже существует',
			'addFolder.pathTaken' => 'Эта папка уже добавлена',
			'addFolder.access' => 'Доступ устройств',
			'addFolder.accessHint' => 'Выберите, какие сопряжённые устройства могут синхронизировать папку',
			'addFolder.noPeers' => 'Сначала сопрягите устройство, чтобы поделиться папкой',
			'addFolder.send' => 'Отправлять файлы',
			'addFolder.receive' => 'Получать файлы',
			'addFolder.create' => 'Добавить папку',
			'addFolder.gotIt' => 'Понятно',
			_ => null,
		};
	}
}

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [Locale('ja'), Locale('en')];

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = [
    _AppLocalizationsDelegate(),
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  static AppLocalizations of(BuildContext context) {
    final localizations = Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    );
    assert(localizations != null, 'AppLocalizations not found in context.');
    return localizations!;
  }

  bool get isJapanese => locale.languageCode == 'ja';

  String get appTitle => isJapanese ? '旅ログ' : 'Travel Logs';
  String get tabBookshelf => isJapanese ? '旅程' : 'Itinerary';
  String get tabTrips => isJapanese ? '旅程' : 'Trips';
  String get tabNavigate => isJapanese ? '記録' : 'Record';
  String get tabSettings => isJapanese ? '設定' : 'Settings';
  String get aiPlanner => isJapanese ? 'AIプランナー' : 'AI planner';
  String get save => isJapanese ? '保存' : 'Save';
  String get cancel => isJapanese ? 'キャンセル' : 'Cancel';
  String get loading => isJapanese ? '読み込み中...' : 'Loading...';
  String get signOut => isJapanese ? 'サインアウト' : 'Sign out';
  String get signInWithGoogle =>
      isJapanese ? 'Googleでサインイン' : 'Sign in with Google';
  String get signingIn => isJapanese ? 'サインイン中...' : 'Signing in...';
  String get signInDescription => isJapanese
      ? 'Geminiで旅程を作成し、Firestoreに保存し、移動ログや旅行記録をアカウントにひも付けて管理できます。'
      : 'Plan trips with Gemini, store them in Firestore, keep saved travel records, and run mobile tracking sessions tied to your account.';
  String get bookshelfTitle => isJapanese ? '旅程' : 'Itinerary';
  String get savedTravelRecords =>
      isJapanese ? '保存済みの旅行記録' : 'Saved travel records';
  String get signInToKeepRecords => isJapanese
      ? 'サインインすると記録をクラウドに保存できます。'
      : 'Sign in to keep your records in the cloud.';
  String completedSessionsFor(String name) => isJapanese
      ? '$name さんの保存済みセッションと移動ログです。'
      : 'Completed sessions and saved movement logs for $name.';
  String get noSavedRecords => isJapanese
      ? '保存済みの記録はまだありません。移動記録を開始し、停止して保存するとここに追加されます。'
      : 'No saved records yet. Start a navigation session, stop it, and save the log to add a record here.';
  String get recordDetailTitle => isJapanese ? '記録詳細' : 'Record detail';
  String get recordNotFound => isJapanese ? '記録が見つかりません。' : 'Record not found.';
  String get summary => isJapanese ? '概要' : 'Summary';
  String recordedPointsSummary(int pointCount, int durationSeconds) =>
      isJapanese
      ? '$pointCount 件のポイントを記録\n${durationLabel(durationSeconds)}'
      : '$pointCount points recorded\n${durationLabel(durationSeconds)}';
  String showingFirstPoints(int shownCount, int totalCount) => isJapanese
      ? '$totalCount 件中、先頭 $shownCount 件を表示しています。'
      : 'Showing the first $shownCount points of $totalCount.';
  String get tripsTitle => isJapanese ? '旅程' : 'Trips';
  String get newItinerary => isJapanese ? '新しい旅程' : 'New itinerary';
  String get aiPlan => isJapanese ? 'AIで下書き' : 'AI plan';
  String get noItineraries => isJapanese
      ? '旅程はまだありません。手動で作成するか、Geminiで最初の旅を下書きしてください。'
      : 'No itineraries yet. Create one manually or let Gemini draft the first trip.';
  String get itineraryTitle => isJapanese ? '旅程' : 'Itinerary';
  String get tripTitleLabel => isJapanese ? '旅のタイトル' : 'Trip title';
  String get destinationLabel => isJapanese ? '行き先' : 'Destination';
  String startDateButton(String dateLabel) =>
      isJapanese ? '開始日: $dateLabel' : 'Start: $dateLabel';
  String endDateButton(String dateLabel) =>
      isJapanese ? '終了日: $dateLabel' : 'End: $dateLabel';
  String get saveOverview => isJapanese ? '概要を保存' : 'Save overview';
  String get saving => isJapanese ? '保存中...' : 'Saving...';
  String get membersTitle => isJapanese ? '参加メンバー' : 'Members';
  String memberRole(String email, String roleLabel) =>
      isJapanese ? '$email ・ $roleLabel' : '$email - $roleLabel';
  String get shareEmailLabel => isJapanese
      ? '共有するGoogleアカウントのメールアドレス'
      : 'Share with a signed-in Google account email';
  String get shareRoleLabel => isJapanese ? '共有権限' : 'Share role';
  String get addViewer => isJapanese ? '閲覧者を追加' : 'Add viewer';
  String get sharing => isJapanese ? '共有中...' : 'Sharing...';
  String get dailyPlan => isJapanese ? '日別プラン' : 'Daily plan';
  String get noDailyPlan => isJapanese
      ? '日別プランはまだありません。AIプランナーから生成してください。'
      : 'No daily plan yet. Generate one from the AI planner.';
  String dayLabel(int dayNumber, String dateLabel) =>
      isJapanese ? '$dayNumber 日目 ・ $dateLabel' : 'Day $dayNumber - $dateLabel';
  String daySummary(int dayNumber, String summary) =>
      isJapanese ? '$dayNumber 日目: $summary' : 'Day $dayNumber: $summary';
  String get titleAndDestinationRequired =>
      isJapanese ? 'タイトルと行き先は必須です。' : 'Title and destination are required.';
  String get signInRequiredToCreateItinerary => isJapanese
      ? '旅程を作成するにはサインインが必要です。'
      : 'You must be signed in to create an itinerary.';
  String get itinerarySaved => isJapanese ? '旅程を保存しました。' : 'Itinerary saved.';
  String get saveBeforeSharing => isJapanese
      ? '共有する前に旅程を保存してください。'
      : 'Save the itinerary before sharing it.';
  String get enterEmailAddress =>
      isJapanese ? 'メールアドレスを入力してください。' : 'Enter an email address.';
  String get viewerAdded => isJapanese ? '閲覧者を追加しました。' : 'Viewer added.';
  String get viewerRemoved => isJapanese ? '閲覧者を削除しました。' : 'Viewer removed.';
  String get aiDraftTitle => isJapanese ? 'AI旅程ドラフト' : 'AI itinerary draft';
  String get travelStyleLabel => isJapanese ? '旅のスタイル' : 'Travel style';
  String get companionsLabel => isJapanese ? '同行者' : 'Companions';
  String get budgetLevelLabel => isJapanese ? '予算感' : 'Budget level';
  String get notesLabel => isJapanese ? '要望・メモ' : 'Notes and preferences';
  String get generateDraft => isJapanese ? 'ドラフトを生成' : 'Generate draft';
  String get generating => isJapanese ? '生成中...' : 'Generating...';
  String get preview => isJapanese ? 'プレビュー' : 'Preview';
  String get saveItinerary => isJapanese ? '旅程を保存' : 'Save itinerary';
  String get signInRequiredToSaveItinerary => isJapanese
      ? '旅程を保存するにはサインインが必要です。'
      : 'You must be signed in to save an itinerary.';
  String get navigateTitle => isJapanese ? '記録' : 'Record';
  String get todayNavigation => isJapanese ? '今日の移動プラン' : "Today's navigation";
  String get activeItineraryLabel => isJapanese ? '利用中の旅程' : 'Active itinerary';
  String get selectItineraryHint => isJapanese
      ? '旅程を作成または選択すると、移動記録を利用できます。'
      : 'Create or select an itinerary to use navigation and tracking.';
  String get noTodayPlan => isJapanese
      ? '今日は予定された日別プランがありません。'
      : 'No day plan is scheduled for today.';
  String get actionLogSession =>
      isJapanese ? '移動ログセッション' : 'Action log session';
  String get start => isJapanese ? '開始' : 'Start';
  String get stop => isJapanese ? '停止' : 'Stop';
  String get saveToCloud => isJapanese ? 'クラウド保存' : 'Save to cloud';
  String get discard => isJapanese ? '破棄' : 'Discard';
  String get trackingStatus => isJapanese ? '移動記録の状態' : 'Tracking status';
  String statusValue(String label) =>
      isJapanese ? '状態: $label' : 'Status: $label';
  String tripValue(String title) => isJapanese ? '旅程: $title' : 'Trip: $title';
  String startedValue(String value) =>
      isJapanese ? '開始: $value' : 'Started: $value';
  String endedValue(String value) =>
      isJapanese ? '終了: $value' : 'Ended: $value';
  String pointsValue(int count) =>
      isJapanese ? 'ポイント数: $count' : 'Points: $count';
  String distanceValue(double meters) => isJapanese
      ? '移動距離: ${meters.toStringAsFixed(0)} m'
      : 'Distance: ${meters.toStringAsFixed(0)} m';
  String transportValue(String label) =>
      isJapanese ? '移動手段: $label' : 'Transport label: $label';
  String get trackingSessionSaved =>
      isJapanese ? '移動記録を保存しました。' : 'Tracking session saved.';
  String get settingsTitle => isJapanese ? '設定' : 'Settings';
  String get bootstrapErrorTitle => isJapanese
      ? 'Firebase の設定が不完全です。'
      : 'Firebase configuration is incomplete.';
  String get bootstrapErrorBody => isJapanese
      ? '`flutterfire configure --project=<project-id>` を実行し、生成されたネイティブ設定ファイルを追加してから起動してください。'
      : 'Run `flutterfire configure --project=<project-id>` and add generated native config files before launching the app.';
  String get languageSectionTitle => isJapanese ? '表示言語' : 'Language';
  String get languageSectionDescription => isJapanese
      ? 'アプリの表示言語を切り替えます。既定は日本語です。'
      : 'Choose the app language. Japanese is the default.';
  String get japanese => isJapanese ? '日本語' : 'Japanese';
  String get english => isJapanese ? '英語' : 'English';
  String get currentLanguageTitle => isJapanese ? '現在の言語' : 'Current language';
  String get accountSectionTitle => isJapanese ? 'アカウント' : 'Account';
  String signedInAs(String name) =>
      isJapanese ? '$name でサインイン中' : 'Signed in as $name';
  String get defaultTravelTitle => isJapanese ? '春の街歩き' : 'Spring city break';
  String get defaultDestination => isJapanese ? '京都' : 'Kyoto';
  String get defaultTravelStyle => isJapanese
      ? '徒歩中心、地元の食事、ゆったりしたペース'
      : 'Walkable, local food, moderate pace';
  String get defaultCompanions => isJapanese ? '大人2名' : '2 adults';
  String get defaultBudget => isJapanese ? '中程度' : 'mid-range';
  String get defaultNotes => isJapanese
      ? '景色の良いルート、コーヒーブレイク、特別な夕食を1回入れたいです。'
      : 'Prefer scenic routes, coffee breaks, and one special dinner.';
  String get createTripTitle =>
      isJapanese ? '旅の始まりを選ぶ' : 'Choose how the trip begins';
  String get createTripHeroDescription => isJapanese
      ? 'AI、JSON、手動作成、行動記録から次のアクションをすばやく開始できます。'
      : 'Start from AI, JSON, manual setup, or a live action log.';
  String get createTripWithAi =>
      isJapanese ? '新しい旅程をAIで作成' : 'Create a new itinerary with AI';
  String get createTripWithAiDescription => isJapanese
      ? '目的地や好みを入力して、日別プランの下書きを生成します。'
      : 'Generate a day-by-day draft from your destination and preferences.';
  String get importTripFromJson =>
      isJapanese ? '新しい旅程をJSONからインポート' : 'Import a new itinerary from JSON';
  String get importTripFromJsonDescription => isJapanese
      ? '外部で作成した旅程データを貼り付けて保存します。'
      : 'Paste itinerary data from another tool and save it here.';
  String get createTripManually =>
      isJapanese ? '新しい旅程を手動で作成' : 'Create a new itinerary manually';
  String get createTripManuallyDescription => isJapanese
      ? 'タイトル、行き先、日程からシンプルに作成します。'
      : 'Start with title, destination, and travel dates.';
  String get recordAction => isJapanese ? '行動を記録する' : 'Record an action';
  String get recordActionDescription => isJapanese
      ? '移動中の位置情報を使って、旅のログを保存します。'
      : 'Capture a movement log while you are on the road.';
  String get importJsonGuide => isJapanese
      ? 'title、destination、startDate、endDate、days を含むJSONを貼り付けてください。日付は ISO-8601 形式に対応しています。'
      : 'Paste JSON with title, destination, startDate, endDate, and days. ISO-8601 dates are supported.';
  String get importJsonInputLabel => isJapanese ? '旅程JSON' : 'Itinerary JSON';

  String statusLabel(String statusName) {
    switch (statusName) {
      case 'idle':
        return isJapanese ? '待機中' : 'Idle';
      case 'running':
        return isJapanese ? '記録中' : 'Running';
      case 'stopped':
        return isJapanese ? '停止中' : 'Stopped';
      case 'saving':
        return isJapanese ? '保存中' : 'Saving';
      case 'error':
        return isJapanese ? 'エラー' : 'Error';
      default:
        return statusName;
    }
  }

  String transportLabel(String transportName) {
    switch (transportName) {
      case 'walk':
        return isJapanese ? '徒歩' : 'Walk';
      case 'rail':
        return isJapanese ? '鉄道' : 'Rail';
      case 'mixed':
        return isJapanese ? '混在' : 'Mixed';
      default:
        return transportName;
    }
  }

  String roleLabel(String roleName) {
    switch (roleName) {
      case 'owner':
        return isJapanese ? '所有者' : 'Owner';
      case 'editor':
        return isJapanese ? '編集者' : 'Editor';
      case 'viewer':
        return isJapanese ? '閲覧者' : 'Viewer';
      default:
        return roleName;
    }
  }

  String dateLabel(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    if (isJapanese) {
      return '${date.year}年$month月$day日';
    }
    return '${date.year}-$month-$day';
  }

  String dateTimeLabel(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    if (isJapanese) {
      return '${value.year}年$month月$day日 $hour:$minute';
    }
    return '${value.year}-$month-$day $hour:$minute';
  }

  String durationLabel(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    if (isJapanese) {
      if (hours > 0) {
        return '$hours時間$minutes分';
      }
      return '$minutes分';
    }
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  String userFacingError(Object error) {
    final message = error.toString();
    if (message.contains('Title and destination are required.')) {
      return titleAndDestinationRequired;
    }
    if (message.contains('You must be signed in to create an itinerary.')) {
      return signInRequiredToCreateItinerary;
    }
    if (message.contains('You must be signed in to save an itinerary.')) {
      return signInRequiredToSaveItinerary;
    }
    if (message.contains('You must be signed in to save a tracking session.')) {
      return isJapanese
          ? '移動記録を保存するにはサインインが必要です。'
          : 'You must be signed in to save a tracking session.';
    }
    if (message.contains(
      'Location permission is required to start tracking.',
    )) {
      return isJapanese
          ? '移動記録を開始するには位置情報の許可が必要です。'
          : 'Location permission is required to start tracking.';
    }
    if (message.contains('Location services are disabled on this device.')) {
      return isJapanese
          ? 'この端末では位置情報サービスが無効です。'
          : 'Location services are disabled on this device.';
    }
    if (message.contains('Save the itinerary before sharing it.')) {
      return saveBeforeSharing;
    }
    if (message.contains('Enter an email address.')) {
      return enterEmailAddress;
    }
    if (message.contains('Itinerary saved.')) {
      return itinerarySaved;
    }
    if (message.contains('Viewer added.')) {
      return viewerAdded;
    }
    if (message.contains('Viewer removed.')) {
      return viewerRemoved;
    }
    if (message.contains('Google sign-in completed without a Firebase user.')) {
      return isJapanese
          ? 'Googleサインインは完了しましたが、Firebaseユーザーを取得できませんでした。'
          : 'Google sign-in completed without a Firebase user.';
    }
    if (message.contains('No registered user was found for ')) {
      final email = message
          .split('No registered user was found for ')
          .last
          .replaceAll('.', '');
      return isJapanese
          ? '$email に対応する登録ユーザーが見つかりません。'
          : 'No registered user was found for $email.';
    }
    if (message.contains('Itinerary not found.')) {
      return isJapanese ? '旅程が見つかりません。' : 'Itinerary not found.';
    }
    if (message.contains('The owner cannot be removed from the itinerary.')) {
      return isJapanese
          ? '所有者を旅程から削除することはできません。'
          : 'The owner cannot be removed from the itinerary.';
    }
    if (message.contains('Gemini returned an empty itinerary draft.')) {
      return isJapanese
          ? 'Geminiが空の旅程ドラフトを返しました。'
          : 'Gemini returned an empty itinerary draft.';
    }
    if (message.contains('[cloud_firestore/permission-denied]')) {
      return isJapanese
          ? 'Firestoreへのアクセス権限がありません。Firebaseルールを確認してください。'
          : 'Firestore denied the request. Check your Firebase rules.';
    }
    return message;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales.any(
    (supported) => supported.languageCode == locale.languageCode,
  );

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture(AppLocalizations(locale));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

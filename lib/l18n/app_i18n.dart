class AppI18n {
  final String lang;
  const AppI18n(this.lang);

  String _pick(String az, String en, String ru) {
    if (lang == 'en') return en;
    if (lang == 'ru') return ru;
    return az;
  }

  String get appName => 'Queue Manager';
  String get login => _pick('Daxil ol', 'Sign in', 'Войти');
  String get register => _pick('Qeydiyyat', 'Register', 'Регистрация');
  String get signOut => _pick('Çıxış', 'Sign out', 'Выйти');
  String get fullName => _pick('Ad və soyad', 'Full name', 'Имя и фамилия');
  String get phone => _pick('Telefon nömrəsi', 'Phone number', 'Номер телефона');
  String get email => _pick('E-poçt', 'Email', 'Эл. почта');
  String get password => _pick('Şifrə', 'Password', 'Пароль');
  String get welcomeBack => _pick('Xoş gəldiniz', 'Welcome back', 'С возвращением');
  String get serverUrl => _pick('Server ünvanı', 'Server URL', 'Адрес сервера');
  String get save => _pick('Yadda saxla', 'Save', 'Сохранить');
  String get cancel => _pick('Ləğv et', 'Cancel', 'Отмена');
  String get next => _pick('İrəli', 'Next', 'Далее');
  String get back => _pick('Geri', 'Back', 'Назад');
  String get search => _pick('Axtar...', 'Search...', 'Поиск...');
  String get loading => _pick('Yüklənir...', 'Loading...', 'Загрузка...');
  String get noData => _pick('Hələ məlumat yoxdur', 'No records yet', 'Данных пока нет');
  String get ticketsTab => _pick('Növbələr', 'Queue', 'Очередь');
  String get reserveTab => _pick('Rezerv', 'Reserve', 'Бронь');
  String get notificationsTab => _pick('Bildiriş', 'Alerts', 'Уведомления');
  String get profileTab => _pick('Profil', 'Profile', 'Профиль');
  String get companyCode => _pick('Şirkət identifikator kodu', 'Company identifier code', 'Код компании');
  String get enterCompanyCode => _pick('Məs. BKB-01', 'e.g. BKB-01', 'напр. BKB-01');
  String get selectFromList => _pick('Və ya siyahıdan seçin', 'Or select from list', 'Или выберите из списка');
  String get selectCompany => _pick('Şirkət seçimi', 'Select company', 'Выбор компании');
  String get selectBranch => _pick('Filial seçimi', 'Select branch', 'Выбор филиала');
  String get selectService => _pick('Xidmət seçin və növbə götürün', 'Select a service to join the queue', 'Выберите услугу для получения талона');
  String get yourTicket => _pick('Sizin növbə nömrəniz', 'Your ticket number', 'Ваш номер очереди');
  String get assignedDesk => _pick('Masa', 'Desk', 'Стол');
  String get waitingAhead => _pick('Qarşınızda gözləyən', 'Ahead of you', 'Перед вами');
  String get waitingCount => _pick('gözləyir', 'waiting', 'ожидает');
  String get min => _pick('dəq', 'min', 'мин');
  String get switchService => _pick('Xidməti dəyiş', 'Switch service', 'Сменить услугу');
  String get cancelTicket => _pick('Ləğv et', 'Cancel', 'Отменить');
  String get receptionistMode => _pick('Resepsionist rejimi', 'Receptionist mode', 'Режим ресепшн');
  String get guestName => _pick('Müştəri adı', 'Customer name', 'Имя клиента');
  String get makeReservation => _pick('Onlayn rezervasiya', 'Online reservation', 'Онлайн-бронь');
  String get myReservations => _pick('Rezervasiyalarım', 'My reservations', 'Мои бронирования');
  String get payAndConfirm => _pick('Ödə və təsdiqlə', 'Pay & confirm', 'Оплатить и подтвердить');
  String get inAppPayment => _pick('Tətbiqdaxili ödəniş', 'In-app payment', 'Оплата в приложении');
  String get cardLast4Hint => _pick('Kartın son 4 rəqəmi (demo)', 'Last 4 card digits (demo)', 'Последние 4 цифры карты (демо)');
  String get free => _pick('Pulsuz', 'Free', 'Бесплатно');
  String get markAllRead => _pick('Hamısını oxunmuş et', 'Mark all read', 'Прочитать все');
  String get notifications => _pick('Bildirişlər', 'Notifications', 'Уведомления');
  String get pushNotifications => _pick('Push bildirişlər (FCM)', 'Push notifications (FCM)', 'Push-уведомления (FCM)');
  String get activeTicketWarning => _pick(
        'Aktiv növbəniz var. Yeni növbə götürmək üçün əvvəlcə mövcud növbənizi bitirin, dəyişdirin və ya ləğv edin.',
        'You already have an active ticket. Finish, switch, or cancel it before taking a new one.',
        'У вас уже есть активный талон. Завершите, переведите или отмените его перед новым.',
      );
  String get companyNotFound => _pick(
        'Bu identifikator koduna uyğun şirkət tapılmadı.',
        'No company matched that identifier code.',
        'Компания с таким кодом не найдена.',
      );
  String get liveConnected => _pick('Canlı bağlantı aktivdir', 'Live connected', 'Прямая связь активна');
  String get reconnecting => _pick('Yenidən qoşulur...', 'Reconnecting...', 'Переподключение...');

  String sectorLabel(String sector) {
    switch (sector) {
      case 'bank':
        return _pick('Bank', 'Bank', 'Банк');
      case 'post':
        return _pick('Poçt', 'Post office', 'Почта');
      case 'hospital':
        return _pick('Xəstəxana', 'Hospital', 'Больница');
      case 'government':
        return _pick('Dövlət xidməti', 'Government', 'Госуслуги');
      case 'telecom':
        return _pick('Telekom', 'Telecom', 'Телеком');
      default:
        return _pick('Digər', 'Other', 'Другое');
    }
  }

  String ticketStatusLabel(String status) {
    switch (status) {
      case 'waiting':
        return _pick('Gözləyir', 'Waiting', 'Ожидает');
      case 'called':
        return _pick('Çağırılıb', 'Called', 'Вызван');
      case 'serving':
        return _pick('Xidmət edilir', 'Serving', 'Обслуживается');
      case 'completed':
        return _pick('Tamamlandı', 'Completed', 'Завершен');
      case 'cancelled':
        return _pick('Ləğv edildi', 'Cancelled', 'Отменен');
      case 'no_show':
        return _pick('Gəlmədi', 'No-show', 'Не явился');
      default:
        return status;
    }
  }
}

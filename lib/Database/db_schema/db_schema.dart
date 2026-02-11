class DbSchema {

  static const String appCategoryMaster = '''
    category_id INTEGER PRIMARY KEY AUTOINCREMENT,
    category_name TEXT,
    status INTEGER,
    isactive TEXT NOT NULL,
    created_by TEXT NOT NULL,
    created_dt TEXT NOT NULL
  ''';

  static const String appFormMaster = '''
    app_form_id INTEGER PRIMARY KEY AUTOINCREMENT,
    form_id INTEGER,
    category_id INTEGER,
    form_name TEXT,
    form_json TEXT,
    added_by INTEGER,
    added_on datetime,
    status INTEGER,
    form_version TEXT,
    isactive INTEGER NOT NULL,
    created_by TEXT NOT NULL,
    created_dt TEXT NOT NULL
  ''';

  static const String appFormSavedData = '''
    entry_id INTEGER PRIMARY KEY AUTOINCREMENT,
    form_id INTEGER,
    category_id INTEGER,
    is_synced INTEGER,
    form_json TEXT,
    added_by INTEGER,
    added_on datetime,
    status INTEGER,
    remote_form_id INTEGER,
    case_struct_id INTEGER,
    case_id INTEGER,
    case_temp_id TEXT,
    app_version TEXT,
    form_version TEXT,
    device_id TEXT,
    mmu_unit_id TEXT,
    record_unique_id TEXT,
    record_case_unique_id TEXT,
    remote_record INTEGER,
    isactive TEXT NOT NULL,
    created_by TEXT NOT NULL,
    created_dt TEXT NOT NULL
  ''';

  static const String appPartialFormData = '''
    entry_id INTEGER PRIMARY KEY AUTOINCREMENT,
    form_id INTEGER,
    category_id INTEGER,
    is_synced INTEGER,
    form_json TEXT,
    remote_partial_form_id INTEGER,
    added_by INTEGER,
    app_version TEXT,
    form_version TEXT,
    case_struct_id INTEGER,
    case_temp_id TEXT,
    case_id INTEGER,
    added_on datetime,
    status INTEGER,
    isactive TEXT NOT NULL,
    created_by TEXT NOT NULL,
    created_dt TEXT NOT NULL
  ''';

  static const String appUserInfo = '''
    local_user_id INTEGER PRIMARY KEY AUTOINCREMENT,
    app_user_id INTEGER,
    center_id INTEGER,
    user_type_id INTEGER,
    first_name TEXT,
    last_name TEXT,
    added_on TEXT,
    status INTEGER,
    country TEXT,
    state TEXT,
    emp_code TEXT,
    zipcode TEXT,
    mmu_role_id INTEGER,
    mmu_unit_id INTEGER,
    mmu_staff_id INTEGER,
    user_role_id INTEGER,
    isactive INTEGER  NOT NULL,
    created_by TEXT NOT NULL,
    created_dt TEXT NOT NULL
  ''';

  static const String appUserLoginInfo = '''
    login_id INTEGER PRIMARY KEY AUTOINCREMENT,
    local_user_id INTEGER,
    app_user_id INTEGER,
    center_id INTEGER,
    user_type_id INTEGER,
    username TEXT,
    password TEXT,
    status INTEGER,
    pin TEXT,
    isPinSet INTEGER,
    isVisibleBiometric INTEGER,
    isactive INTEGER  NOT NULL,
    created_by TEXT NOT NULL,
    created_dt TEXT NOT NULL
  ''';

  static const String appSavedMedia = '''
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    added_by INTEGER,
    form_id INTEGER,
    file_path TEXT,
    remote_form_id INTEGER,
    added_on TEXT,
    fieldId TEXT,
    entryId INTEGER,
    form_version TEXT,
    file_name TEXT,
    file_size TEXT,
    sync_status INTEGER,
    isactive TEXT NOT NULL,
    created_by TEXT NOT NULL,
    created_dt TEXT NOT NULL
  ''';

  static const String appMedixcelMessageTable = '''
    local_message_id INTEGER PRIMARY KEY AUTOINCREMENT,
    local_user_id INTEGER,
    remote_user_id INTEGER,
    to_user_id INTEGER,
    message_json TEXT,
    added_on TEXT,
    is_valid INTEGER,
    is_synced INTEGER,
    isactive TEXT NOT NULL,
    created_by TEXT NOT NULL,
    created_dt TEXT NOT NULL
  ''';

  static const String appMedixcelMessageMedia = '''
    media_id INTEGER PRIMARY KEY AUTOINCREMENT,
    remote_media_id INTEGER,
    local_message_id INTEGER,
    local_media_info TEXT,
    remote_media_url TEXT,
    added_on TEXT,
    is_valid INTEGER,
    is_synced INTEGER,
    isactive TEXT NOT NULL,
    created_by TEXT NOT NULL,
    created_dt TEXT NOT NULL
  ''';

  static const String appMedixcelPages = '''
    page_id INTEGER PRIMARY KEY AUTOINCREMENT,
    remote_page_id INTEGER,
    page_json TEXT,
    client_id INTEGER,
    added_by INTEGER,
    added_on INTEGER,
    page_version TEXT,
    status INTEGER,
    isactive TEXT NOT NULL,
    created_by TEXT NOT NULL,
    created_dt TEXT NOT NULL
  ''';

  static const String appMedixcelCases = '''
    local_case_id INTEGER PRIMARY KEY AUTOINCREMENT,
    remote_case_id INTEGER,
    case_json TEXT,
    client_id INTEGER,
    added_by INTEGER,
    added_on INTEGER,
    status INTEGER,
    isactive TEXT NOT NULL,
    created_by TEXT NOT NULL,
    created_dt TEXT NOT NULL
  ''';

  static const String appMlitePageVisits = '''
    record_id INTEGER PRIMARY KEY AUTOINCREMENT,
    page_id INTEGER,
    added_on datetime,
    user_id INTEGER,
    isactive TEXT NOT NULL,
    created_by TEXT NOT NULL,
    created_dt TEXT NOT NULL
  ''';

  static const String mliteMmuUserRoles = '''
    mmu_role_id INTEGER PRIMARY KEY AUTOINCREMENT,
    mmu_role TEXT,
    status INTEGER,
    isactive TEXT NOT NULL,
    created_by TEXT NOT NULL,
    created_dt TEXT NOT NULL
  ''';

  static const String plannedVillageList = '''
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    planned_village_id INTEGER,
    village_name TEXT,
    village_info TEXT,
    latitude TEXT,
    longitude TEXT,
    active TEXT,
    date TEXT,
    status INTEGER,
    unit INTEGER,
    created_by INTEGER,        
    created_date_time TEXT,    
    added_by INTEGER,
    added_on TEXT,
    updated_by INTEGER,
    update_on TEXT,
    isactive TEXT NOT NULL,
    created_dt TEXT NOT NULL
  ''';
}

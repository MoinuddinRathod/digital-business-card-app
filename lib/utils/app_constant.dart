// flag for contact sync
const String IS_CONTACT_SYNCED = 'isContactSynced';

// DB NAME
const String DIGITAL_CARD_DB = 'digital_card_db';

// Local DB Tables
const String USERS_LOCAL = 'users_local';
const String CONNECTIONS_LOCAL = 'connections_local';
const String DIRECTORY_MEMBERS_LOCAL = 'directory_members_local';
const String SYNC_INFO = 'sync_info';

////////////// TABLES ////////////
const String PROFILES = 'profiles';
// Columns
const String PROFILE_ID = 'profile_id';
const String TEMPLATE_ID = 'template_id';
const String PROFILE_IMAGE = 'profile_image';
const String PROFILE_FONT = 'profile_font';

const String PROFILE_CREATED_AT = 'profile_created_at';
const String PROFILE_UPDATED_AT = 'profile_updated_at';

//////////// GROUPS ////////////
// Columns
const String GROUP_ID = 'group_id';
const String GROUP_CREATED_BY = 'group_created_by';
const String GROUP_CREATED_AT = 'group_created_at';
const String GROUP_UPDATED_AT = 'group_updated_at';

//////////////  Users //////////////
const String USERS = 'users';
// Columns
const String USERNAME = 'username';
const String USERID = 'user_id';
const String DEVICEID = 'device_id';
const String TIMESTAMP = 'timestamp';
const String DEFAULT_PROFILE_ID = 'default_profile_id';

// Auth
const String SIGNIN = 'sign_in';
const String SIGNUP = 'sign_up';
const String EMAIL = 'email';
const String PASSWORD = 'password';
const String LOGIN = 'login';
const String DONT_HAVE_ACCOUNT = 'dont_have_account';
const String REGISTER = 'register';
const String NAME = 'name';
const String CONTACT = 'contact';
const String REPASS = 'repass';
const String ALREADY_HAVE_ACCOUNT = 'already_have_account';

// Error messages
const String ERR_ACCOUNT_ALREADY_EXITS = 'err_account_already_exits';
const String ERR_INVALID_CREDS_OR_USER_NOT_EXITS =
    'err_invalid_creds_or_user_not_exits';
const String ERR_USER_NOT_FOUND = 'err_user_not_found';
const String ERR_WRONG_PASSWORD = 'err_wrong_password';
const String ERR_INVALID_CREDENTIAL = 'err_invalid_credential';
const String ERR_TRY_AGAIN = 'err_try_again';
const String ERR_CHECK_INTERNET = 'err_check_internet';
const String ERR_UNEXPECTED = 'err_unexpected';
const String ERR_SOMETHING_WENT_WRONG = 'err_something_went_wrong';
const String ERR_PASS_NOT_MATCH = 'err_pass_not_match';
const String ERR_WEAK_PASS = 'err_weak_pass';

// Success Messages
const String MSG_LOGIN_SUCCESS = 'msg_login_success';
const String MSG_SIGN_UP_SUCCESS = 'msg_sign_up_success';

// Snack bar titles
const String SUCCESS = 'success';
const String WELCOME = 'welcome';
const String LOGIN_FAILED = 'login_failed';
const String OOPS = 'oops';
const String TOO_MANY_ATTEMPTS = 'too_many_attempts';
const String NETWORK_ERR = 'network_err';
const String FAILED = 'failed';
const String ERROR = 'error';

// validations
const String REQ_USERNAME = 'req_username';
const String REQ_CONTACT = 'req_contact';
const String REQ_PASS = 'req_pass';
const String REQ_RE_PASS = 'req_re_pass';
const String REQ_EMAIL = 'req_email';
const String INVALID_NUMBER = 'invalid_number';
const String INVALID_EMAIL = 'invalid_email';

const String REQ_USER = 'req_user';
const String REQ_GROUP = 'req_group';
const String REQ_GROUP_NAME = 'req_group_name';

const String SELECT_VALID_USER = 'select_valid_user';
const String SELECT_VALID_GROUP = 'select_valid_group';
const String SELECT_VALID_CAT = 'select_valid_cat';
const String REQ_CATNAME = 'req_catname';
const String PRICE_SHOULD_BE = 'price_should_be';
const String STOCK_SHOULD_BE = 'stock_should_be';

// Admin side
// Customers module
const String CUSTOMERS = 'customers';
const String ALL_CUSTOMERS = 'all_customers';

// Orders
const String ALL_ORDERS = 'all_orders';
const String ORDER = 'order';
const String ORDERS = 'orders';
const String QUANTITY = 'quantity';
const String TOTAL_AMOUNT = 'total_amount';
const String DETAILS = 'details';
const String NO_ORDERS = 'no_orders';
const String ORDER_STATUS = 'order_status';
const String ORDER_DETAILS = 'order_details';
const String ITEMS = 'items';
const String ORDER_INFO = 'order_info';
const String CUSTOMER_NAME = 'customer_name';
const String SHIPPING_ADDRESS = 'shipping_address';
const String PAYMENT_METHOD = 'payment_method';
const String CHANGE_STATUS = 'change_status';
const String QTY = 'qty';
const String MSG_ORDER_SUCCESS = 'msg_order_success';
const String CONTINUE_SHOPPING = 'continue_shopping';

// order status
const String PAID = 'paid';
const String DELIVERED = 'delivered';
const String PROCESSING = 'processing';
const String CANCELLED = 'cancelled';
const String SHIPPED = 'shipped';
const String SELECT_STATUS = 'select_status';

// Categories
const String ALL_CATEGORIES = 'all_categories';
const String CATEGORIES = 'categories';
const String NO_CATEGORIES = 'no_categories';
const String MSG_CONFIRM_DELETE_CAT = 'msg_confirm_delete_cat';
const String CATEGORY_NAME = 'category_name';
const String EDIT_CATEGORY = 'edit_category';
const String ADD_CATEGORY = 'add_category';

// Discount group
const String ALL_GROUPS = 'all_groups';
const String DISCOUNT_GROUPS = 'discount_groups';
const String DELETE_GROUP = 'delete_group';
const String MSG_CONFIRM_DELETE_GROUP = 'msg_confirm_delete_group';
const String ASSIGN_DESCOUNT_GROUPS = 'assign_discount_groups';
const String SELECT_CUSTOMER = 'select_customer';
const String CUSTOMER = 'customer';
const String SELECT_GROUP = 'select_group';
const String GROUP = 'group';
const String ASSIGN = 'assign';
const String ADD_GROUP = 'add_group';
const String EDIT_GROUP = 'edit_group';
const String GROUP_NAME = 'group_name';
const String DISCOUNT_PERCENTAGE = 'discount_percentage';
const String PERCENTAGE_SHOULD_BE = 'percentage_should_be';

// Products
const String ALL_PRODUCTS = 'all_products';
const String PRODUCT_IMAGE = 'product_image';
const String PRODUCT = 'product';
const String AVAILABLE = 'available';
const String NOT_AVAILABLE = 'not_available';
const String EDIT = 'edit';
const String DELETE = 'delete';
const String DELETE_PRODUCT = 'delete_product';
const String MSG_CONFIRM_DELETE_PRODUCT = 'msg_confirm_delete_product';
const String SORT_BY = 'sort_by';
const String FILTERS = 'filters';
const String ADD_TO_CART = 'add_to_cart';
const String OUT_OF_STOCK = 'out_of_stock';
const String MSG_PRODUCT_NOT_AVAILABLE_RIGHT_NOW =
    'msg_product_not_available_right_now';

const String READ_LESS = 'read_less';
const String READ_MORE = 'read_more';
const String ADD_PRODUCT = 'add_product';
const String EDIT_PRODUCT = 'edit_product';
const String PRODUCT_NAME = 'product_name';
const String PRICE = 'price';
const String STOCK_QTY = 'stock_qty';
const String SELECT_CATEGORY = 'select_category';
const String DESCRIPTION = 'description';
const String NO_IMAGE_SELECTED = 'no_image_selected';

const String FAVORITES = 'favorites';
const String NO_FAVORITES_FOUND = 'no_favorites_found';

// filter options
// constants.dart
const String SORT_MOST_POPULAR = 'sort_most_popular';
const String SORT_PRICE_LOW_HIGH = 'sort_price_low_high';
const String SORT_PRICE_HIGH_LOW = 'sort_price_high_low';
const String SORT_A_Z = 'sort_a_z';
const String SORT_Z_A = 'sort_z_a';

// Dashboard
const String HELLO = 'hello';
const String PRODUCTS = 'products';
const String ORDER_SUMMARY = 'order_summary';
const String MOST_SELLING_PRODUCT = 'most_selling_product';
const String NO_PRODUCTS_FOUND = 'no_products_found';
const String SOLD = 'sold';

// Customer Side
// Profile
const String MY_PROFILE = 'my_profile';
const String MY_ORDERS = 'my_orders';
const String SHIPPING_ADDRESSES = 'shipping_addresses';
const String LOGOUT = 'logout';

//messages
const String MSG_LOGOUT = 'msg_logout';
const String PROFILE_UPDATED = 'profile_updated';
const String PROFILE_UPDATE_FAILED = 'profile_update_failed';
const String SEARCH = 'search';
const String ARE_YOU_SURE = 'are_you_sure';
const String CANCEL = 'cancel';

// Navbar
const String HOME = 'home';
const String SHOP = 'shop';
const String FAVORITE = 'favorite';
const String PROFILE = 'profile';

// CART
const String MY_CART = 'my_cart';
const String EMPTY_CART = 'empty_cart';
const String ADD_SHIPPING_ADDRESS = 'add_shipping_address';
const String CHECKOUT = 'checkout';
const String LIMITED_STOCK = 'limited_stock';
const String LIMITED_STOCK_AVAILABLE = 'limited_stock_available';
const String CHANGE = 'change';
const String DELIVERY = 'delivery';
const String SUMMARY = 'summary';

// Address
const String NO_ADDRESS_FOUND = 'no_address_found';
const String REMOVE = 'remove';
const String USE_AS_SHIPPING_ADDRESS = 'use_as_shipping_address';

const String ADD = 'add';
const String REQ_THIS_FIELD = 'req_this_field';

// controller
// Snack bar Messages
const String MSG_SELECT_USER_AND_GROUP = 'msg_select_user_and_group';
const String MSG_SELECT_USER = 'msg_select_user';
const String MSG_SELECT_GROUP = 'msg_select_group';
const String MSG_GROUP_ASSIGNED_SUCCESS = 'msg_group_assigned_success';
const String MSG_FAILED_ASSIGN_GROUP = 'msg_failed_assign_group';

const String GROUP_ALREADY_EXISTS = 'group_already_exists';

const String MSG_FAILED_TO_ADD_GROUP = 'msg_failed_to_add_group';
const String MSG_GROUP_ADDED_SUCCESS = 'msg_group_added_success';
const String MSG_FAILED_TO_UPDATE_GROUP = 'msg_failed_to_update_group';
const String MSG_GROUP_UPDATED_SUCCESS = 'msg_group_updated_success';
const String MSG_SOMETHING_WENT_WRONG = 'msg_something_went_wrong';
const String MSG_GROUP_DELETED_SUCCESS = 'msg_group_deleted_success';
const String MSG_FAILED_TO_DELETE_GROUP = 'msg_failed_to_delete_group';

const String MSG_STATUS_UPDATE_SUCCESS = 'msg_status_update_success';
const String MSG_STATUS_UPDATE_FAILED = 'msg_status_update_failed';

const String WARNING = 'warning';
const String IMAGE_MISSING = 'image_missing';

// Messages
const String MSG_FAILED_TO_FETCH_PRODUCT = 'msg_failed_to_fetch_product';
const String MSG_PRODUCT_ADDED_SUCCESS = 'msg_product_added_success';
const String MSG_FAILED_TO_ADD_PRODUCT = 'msg_failed_to_add_product';
const String MSG_PRODUCT_ALREADY_EXISTS = 'msg_product_already_exists';
const String MSG_PRODUCT_UPDATED_SUCCESS = 'msg_product_updated_success';
const String MSG_FAILED_TO_UPDATE_PRODUCT = 'msg_failed_to_update_product';
const String MSG_PRODUCT_DELETED_SUCCESS = 'msg_product_deleted_success';
const String MSG_FAILED_TO_DELETE_PRODUCT = 'msg_failed_to_delete_product';
const String MSG_IMAGE_REQUIRED = 'msg_image_required';

// Messages
const String MSG_PROFILE_UPDATE_SUCCESS = 'msg_profile_update_success';
const String MSG_PROFILE_UPDATE_FAILED = 'msg_profile_update_failed';

const String MSG_ADDRESS_ADDED_SUCCESS = 'msg_address_added_success';
const String ERR_FAILED_TO_ADD_ADDRESS = 'err_failed_to_add_address';
const String MSG_ADDRESS_UPDATED_SUCCESS = 'msg_address_updated_success';
const String ERR_FAILED_TO_UPDATE_ADDRESS = 'err_failed_to_update_address';

const String MSG_ADD_TO_CART_SUCCESS = 'msg_add_to_cart_success';
const String ERR_FAILED_TO_ADD_PRODUCT_IN_CART =
    'err_failed_to_add_product_in_cart';
const String MSG_CURRENTLY_OUT_OF_STOCK = 'msg_currently_out_of_stock';

// ---------- OrderController ----------
const String TITLE_PAYMENT_FAILED = 'title_payment_failed';
const String TITLE_EXTERNAL_WALLET = 'title_external_wallet';

const String MSG_PAYMENT_COMPLETED = 'msg_payment_completed';
const String MSG_ORDER_FAILED = 'msg_order_failed';
const String MSG_PAYMENT_CANCELLED = 'msg_payment_cancelled';
const String MSG_NETWORK_ERROR = 'msg_network_error';
const String MSG_INSUFFICIENT_FUNDS = 'msg_insufficient_funds';
const String MSG_INVALID_PAYMENT_METHOD = 'msg_invalid_payment_method';
const String MSG_AUTH_FAILED = 'msg_auth_failed';
const String MSG_UNEXPECTED_ERROR = 'msg_unexpected_error';

const String USE_THIS_LOCATION = 'use_this_location';
const String LOCATION_NOT_SELECTED = 'location_not_selected';
const String TAP_ON_THE_MAP_THEN_PRESS_USE_THIS_LOCATION =
    'tap_on_the_map_then_press_use_this_location';

const String UPDATE_PROFILE = 'update_profile';
const String SAVE_CHANGES = 'save_changes';

const String SELECT_ADDRESS = 'select_address';
const String SELECT_LANGUAGE = 'select_language';

// NEW KEYS
const String LOG_IN_SIGN_UP_ACCESS_ACCOUNT = 'log_in_sign_up_access_account';
const String CONTINUE = 'continue';
const String ENTER_6_DIGIT_CODE = 'enter_6_digit_code';
const String VERIFY = 'verify';
const String LETS_START_WITH_BASIC = 'lets_start_with_basic';
const String TELL_US_ABOUT_YOURSELF = 'tell_us_about_yourself';
const String FIRST_NAME = 'first_name';
const String LAST_NAME = 'last_name';
const String GREAT_TO_MEET_YOU = 'great_to_meet_you';
const String JUST_FEW_MORE_DETAILS = 'just_few_more_details';
const String EMAIL_ADDRESS = 'email_address';
const String MAKE_YOUR_CARD_STAND_OUT = 'make_your_card_stand_out';
const String ADD_PHOTO_OF_YOURSELF = 'add_photo_of_yourself';
const String UPLOAD_PHOTO = 'upload_photo';
const String SELECT_THEME = 'select_theme';
const String CHOOSE_LOOK_FOR_CARD = 'choose_look_for_card';
const String SELECTED = 'selected';
const String NEW_PROFILE = 'new_profile';
const String EDIT_PROFILE = 'edit_profile';
const String PREVIEW = 'preview';
const String SAVE = 'save';
const String DISPLAY = 'display';
const String INFORMATION = 'information';
const String SOCIAL = 'social';
const String SETUP_PROFILE = 'setup_profile';
const String SKIP = 'skip';
const String FINISH_SETUP = 'finish_setup';
const String NEXT = 'next';
const String SETTINGS = 'settings';
const String DONE = 'done';
const String CHOOSE_TEMPLATE = 'choose_template';
const String FONT_SETTINGS = 'font_settings';
const String FONT_FAMILY = 'font_family';
const String FONT_STYLE = 'font_style';
const String COLOR_CUSTOMIZATION = 'color_customization';
const String PERSONAL_INFORMATION = 'personal_information';
const String ENTER_YOUR_FIRST_NAME = 'enter_your_first_name';
const String ENTER_YOUR_LAST_NAME = 'enter_your_last_name';
const String MOBILE = 'mobile';
const String ADDRESS = 'address';
const String ENTER_COMPANY_NAME = 'enter_company_name';
const String COMPANY_INFORMATION = 'company_information';
const String COMPANY_NAME = 'company_name';
const String COMPANY_ADDRESS = 'company_address';
const String COMPANY_EMAIL = 'company_email';
const String COMPANY_PHONE = 'company_phone';
const String ADDITIONAL_LOCATIONS = 'additional_locations';
const String ADD_LOCATION = 'add_location';
const String NO_ADDITIONAL_LOCATIONS_ADDED = 'no_additional_locations_added';
const String ENTER_LOCATION_ADDRESS = 'enter_location_address';
const String PHONE = 'phone';
const String PRODUCTS_AND_SERVICES = 'products_and_services';
const String ADD_PRODUCT_SERVICE = 'add_product_service';
const String NO_PRODUCTS_SERVICES_ADDED = 'no_products_services_added';
const String KEYWORDS_CATEGORIES = 'keywords_categories';
const String DESCRIBE_YOUR_PRODUCT_SERVICE = 'describe_your_product_service';
const String LINKS = 'links';
const String SOCIAL_MEDIA_LINKS = 'social_media_links';
const String TAP_TO_ADD_SOCIAL_MEDIA_PROFILES =
    'tap_to_add_social_media_profiles';
const String YOUR_SOCIAL_LINKS = 'your_social_links';
const String AVAILABLE_PLATFORMS = 'available_platforms';
const String ENTER_COMPLETE_URLS = 'enter_complete_urls';
const String CONNECTED_WITH_ME = 'connected_with_me';
const String DIRECTORY = 'directory';
const String GROUPS = 'groups';
const String CONTACTS = 'contacts';
const String IS_LOGGED_IN = 'is_logged_in';

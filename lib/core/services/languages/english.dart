import '../../../utils/app_constant.dart';

Map<String, String> english = {
  // auth
  SIGNIN: 'Sign in',
  SIGNUP: 'Sign Up',
  EMAIL: 'Email',
  PASSWORD: 'Password',
  LOGIN: 'Login',
  DONT_HAVE_ACCOUNT: "Don't have an account ?",
  REGISTER: 'Register',
  NAME: 'Name',
  CONTACT: 'Contact',
  REPASS: 'Re-Password',
  ALREADY_HAVE_ACCOUNT: 'Already have account',

  // Error messages
  ERR_ACCOUNT_ALREADY_EXITS: 'The account already exists for that email.',
  ERR_INVALID_CREDS_OR_USER_NOT_EXITS: 'Invalid credential or user not exists!',

  ERR_USER_NOT_FOUND: 'No user found for that email.',
  ERR_WRONG_PASSWORD: 'Wrong password provided.',
  ERR_INVALID_CREDENTIAL: 'Invalid email or password.',
  ERR_TRY_AGAIN: 'Try again later.',
  ERR_CHECK_INTERNET: 'Check your internet connection.',
  ERR_UNEXPECTED: 'Unexpected error occurred.',
  ERR_SOMETHING_WENT_WRONG: 'Something went wrong!',
  ERR_PASS_NOT_MATCH: 'Password not matched!',
  ERR_WEAK_PASS: 'The password provided is too weak.',

  // Success Messages
  MSG_LOGIN_SUCCESS: 'You have successfully logged in!',
  MSG_SIGN_UP_SUCCESS: "You've successfully signed up!",

  // Snack bar titles
  SUCCESS: 'Success',
  WELCOME: 'Welcome!',
  LOGIN_FAILED: "Login failed",
  OOPS: 'Oops!',
  TOO_MANY_ATTEMPTS: 'Too Many Attempts',
  NETWORK_ERR: 'Network Error',
  FAILED: 'Failed',
  ERROR: "Error!",

  // validations
  REQ_USERNAME: 'user name is required',
  REQ_CONTACT: 'contact name is required',
  REQ_PASS: 'password is required',
  REQ_RE_PASS: 're password name is required',
  REQ_EMAIL: 'email name is required',
  INVALID_NUMBER: 'enter valid contact',
  INVALID_EMAIL: 'enter valid email',

  REQ_USER: 'user is required',
  REQ_GROUP: 'Group is required',
  REQ_GROUP_NAME: 'group name is required',

  SELECT_VALID_USER: 'Please select a valid user from the list',
  SELECT_VALID_GROUP: 'Please select a valid group from the list',
  SELECT_VALID_CAT: 'Please select a valid category from the list',
  REQ_CATNAME: 'category name is required',
  PRICE_SHOULD_BE: 'price must be grater than 0',
  STOCK_SHOULD_BE: 'stock must be grater than 0',

  // Admin side
  // Customers module
  CUSTOMERS: 'Customers',
  ALL_CUSTOMERS: 'All Customers',

  // Orders
  ALL_ORDERS: 'All Orders',
  ORDER: 'Order',
  QUANTITY: 'Quantity',
  TOTAL_AMOUNT: 'Total Amount',
  DETAILS: 'Details',
  NO_ORDERS: 'No orders',
  ORDER_STATUS: 'Status',
  ORDER_DETAILS: 'Order details',
  ITEMS: 'Items',
  ORDER_INFO: 'Order Information',
  CUSTOMER_NAME: 'Customer name',
  SHIPPING_ADDRESS: 'Shipping address',
  PAYMENT_METHOD: "Payment method",
  CHANGE_STATUS: 'Change Status',
  QTY: 'Qty',
  MSG_ORDER_SUCCESS:
      'Your order will be delivered soon.\nThank you for choosing our app!',
  CONTINUE_SHOPPING: 'Continue shopping !',

  // order status
  PAID: "Paid",
  DELIVERED: "Delivered",
  PROCESSING: "Processing",
  CANCELLED: "Cancelled",
  SHIPPED: "Shipped",
  SELECT_STATUS: 'Select status',

  // Categories
  ALL_CATEGORIES: 'All categories',
  CATEGORIES: 'Categories',
  NO_CATEGORIES: 'Categories not found',
  MSG_CONFIRM_DELETE_CAT: 'Are you sure you want to delete this category ?',
  CATEGORY_NAME: 'Category name',
  EDIT_CATEGORY: 'Edit Category',
  ADD_CATEGORY: 'Add Category',

  // Discount group
  ALL_GROUPS: 'All groups',
  DISCOUNT_GROUPS: 'Discount groups',
  DELETE_GROUP: 'Delete group',
  MSG_CONFIRM_DELETE_GROUP: 'Are you sure you want to delete this group?',
  ASSIGN_DESCOUNT_GROUPS: "Assign Discount Groups",
  SELECT_CUSTOMER: 'Select customer',
  CUSTOMER: 'Customer',
  SELECT_GROUP: 'Select group',
  GROUP: 'Group',
  ASSIGN: 'Assign',
  ADD_GROUP: "Add group",
  EDIT_GROUP: 'Edit group',
  GROUP_NAME: 'Group name',
  DISCOUNT_PERCENTAGE: 'Discount percentage',
  PERCENTAGE_SHOULD_BE: 'should be > 0',

  // Products
  ALL_PRODUCTS: "All Products",
  PRODUCT_IMAGE: 'Product image',
  PRODUCT: "Product",
  AVAILABLE: 'available',
  NOT_AVAILABLE: 'not available',
  EDIT: 'edit',
  DELETE: 'delete',
  DELETE_PRODUCT: 'Delete Product',
  MSG_CONFIRM_DELETE_PRODUCT: 'Are you sure you want to delete this product ?',
  SORT_BY: 'Sort by',
  FILTERS: 'Filters',
  ADD_TO_CART: 'Add to cart',
  OUT_OF_STOCK: 'Out of stock',
  MSG_PRODUCT_NOT_AVAILABLE_RIGHT_NOW:
      'Sorry this product is not available right now!',

  READ_LESS: 'Read less',
  READ_MORE: 'Read more',
  ADD_PRODUCT: 'Add Product',
  EDIT_PRODUCT: 'Edit Product',
  PRODUCT_NAME: 'Product name',
  PRICE: 'Product price',
  STOCK_QTY: "Stock qty",
  SELECT_CATEGORY: 'Select Category',
  DESCRIPTION: 'description',
  NO_IMAGE_SELECTED: 'No Image selected!',

  FAVORITES: 'Favorites',
  NO_FAVORITES_FOUND: 'No favorites found !',

  // filter options
  // constants.dart
  SORT_MOST_POPULAR: 'Most Popular',
  SORT_PRICE_LOW_HIGH: 'Price: lowest to high',
  SORT_PRICE_HIGH_LOW: 'Price: highest to low',
  SORT_A_Z: 'A-Z',
  SORT_Z_A: 'Z-A',

  // Dashboard
  HELLO: 'Hello',
  PRODUCTS: 'Products',
  ORDER_SUMMARY: 'Order Summary',
  MOST_SELLING_PRODUCT: 'Most Selling Product',
  NO_PRODUCTS_FOUND: 'No Products Found!',
  SOLD: 'Sold',

  // Customer Side
  // Profile
  MY_PROFILE: "My Profile",
  MY_ORDERS: "My Orders",
  SHIPPING_ADDRESSES: "Shipping Addresses",
  LOGOUT: "Logout",

  //messages
  MSG_LOGOUT: "Are you sure?",
  PROFILE_UPDATED: "Profile updated successfully!",
  PROFILE_UPDATE_FAILED: "Failed to update profile!",
  SEARCH: 'Search',
  ARE_YOU_SURE: 'Are you sure ?',
  CANCEL: "Cancel",

  // Navbar
  HOME: "Home",
  SHOP: "Shop",
  FAVORITE: "Favorite",
  PROFILE: "Profile",

  // CART
  MY_CART: 'My Cart',
  EMPTY_CART: "Cart is empty!",
  ADD_SHIPPING_ADDRESS: 'Add Shipping Address',
  CHECKOUT: 'Checkout',
  LIMITED_STOCK: 'Limited stock',
  LIMITED_STOCK_AVAILABLE: 'Limited stock available',
  CHANGE: 'Change',
  DELIVERY: 'Delivery',
  SUMMARY: 'Summary',

  // Address
  NO_ADDRESS_FOUND: 'Select an shipping address',
  REMOVE: 'Remove',
  USE_AS_SHIPPING_ADDRESS: 'Use as the shipping address',

  ADD: 'Add',
  REQ_THIS_FIELD: 'this field is required',

  // controller
  // Snack bar Messages
  MSG_SELECT_USER_AND_GROUP: 'Select user and group!',
  MSG_SELECT_USER: 'Select user!',
  MSG_SELECT_GROUP: 'Select group!',
  MSG_GROUP_ASSIGNED_SUCCESS: 'Group assigned successfully!',
  MSG_FAILED_ASSIGN_GROUP: 'Failed to assign group',

  GROUP_ALREADY_EXISTS: "Group already exists",

  MSG_FAILED_TO_ADD_GROUP: "Failed to add group",
  MSG_GROUP_ADDED_SUCCESS: "Group added successfully!",
  MSG_FAILED_TO_UPDATE_GROUP: "Failed to update group",
  MSG_GROUP_UPDATED_SUCCESS: "Group updated successfully!",
  MSG_SOMETHING_WENT_WRONG: "Something went wrong!",
  MSG_GROUP_DELETED_SUCCESS: "Group deleted successfully!",
  MSG_FAILED_TO_DELETE_GROUP: "Failed to delete group!",

  MSG_STATUS_UPDATE_SUCCESS: "Status updated successfully!",
  MSG_STATUS_UPDATE_FAILED: "Failed to update status!",

  WARNING: "Warning!",
  IMAGE_MISSING: "Image is missing!",

  // Messages
  MSG_FAILED_TO_FETCH_PRODUCT: "Failed to fetch product!",
  MSG_PRODUCT_ADDED_SUCCESS: "Product added successfully!",
  MSG_FAILED_TO_ADD_PRODUCT: "Failed to add product",
  MSG_PRODUCT_ALREADY_EXISTS: "Product already exists",
  MSG_PRODUCT_UPDATED_SUCCESS: "Product updated successfully!",
  MSG_FAILED_TO_UPDATE_PRODUCT: "Failed to update product",
  MSG_PRODUCT_DELETED_SUCCESS: "Product deleted successfully!",
  MSG_FAILED_TO_DELETE_PRODUCT: "Failed to delete product!",
  MSG_IMAGE_REQUIRED: "Image is required",

  // Messages
  MSG_PROFILE_UPDATE_SUCCESS: "Profile updated successfully!",
  MSG_PROFILE_UPDATE_FAILED: "Failed to update profile!",

  MSG_ADDRESS_ADDED_SUCCESS: "Address added successfully!",
  ERR_FAILED_TO_ADD_ADDRESS: "Failed to add address",
  MSG_ADDRESS_UPDATED_SUCCESS: "Address updated successfully!",
  ERR_FAILED_TO_UPDATE_ADDRESS: "Failed to update address",

  MSG_ADD_TO_CART_SUCCESS: "Add to cart successfully!",
  ERR_FAILED_TO_ADD_PRODUCT_IN_CART: "Failed to add product in cart",
  MSG_CURRENTLY_OUT_OF_STOCK: "Currently this product is out of stock",

  // ---------- OrderController ----------
  TITLE_PAYMENT_FAILED: "Payment Failed",
  TITLE_EXTERNAL_WALLET: "External Wallet",

  MSG_PAYMENT_COMPLETED: "Payment completed and order placed",
  MSG_ORDER_FAILED: "Failed to complete order",
  MSG_PAYMENT_CANCELLED: "Payment was cancelled by you.",
  MSG_NETWORK_ERROR: "Network error occurred. Please try again.",
  MSG_INSUFFICIENT_FUNDS: "Payment failed due to insufficient balance.",
  MSG_INVALID_PAYMENT_METHOD:
      "Invalid payment method. Please choose another option.",
  MSG_AUTH_FAILED:
      "Authentication failed. Please enter correct OTP or try again.",
  MSG_UNEXPECTED_ERROR: "An unexpected error occurred. Please try again later.",

  USE_THIS_LOCATION: 'Use this location',
  LOCATION_NOT_SELECTED: 'Location not selected',
  TAP_ON_THE_MAP_THEN_PRESS_USE_THIS_LOCATION:
      "Tap on the map, then press 'Use this location'",

  UPDATE_PROFILE: 'Update Profile',
  SAVE_CHANGES: 'Save changes',

  SELECT_ADDRESS: 'Select address',
  SELECT_LANGUAGE: 'Select language',

  // NEW KEYS
  LOG_IN_SIGN_UP_ACCESS_ACCOUNT: "Log in Sign up to access your account",
  CONTINUE: "Continue",
  ENTER_6_DIGIT_CODE: "Enter 6 digit code to confirm it’s you",
  VERIFY: "Verify",
  LETS_START_WITH_BASIC: "Let's start with your basic",
  TELL_US_ABOUT_YOURSELF: "Tell us a bit about yourself\n What is your name ?",
  FIRST_NAME: "First Name",
  LAST_NAME: "Last Name",
  GREAT_TO_MEET_YOU: "Great to meet you !",
  JUST_FEW_MORE_DETAILS: "Just few more details to set you up..",
  EMAIL_ADDRESS: "Email Address",
  MAKE_YOUR_CARD_STAND_OUT: "Make your card stand out !",
  ADD_PHOTO_OF_YOURSELF: "Add a photo of yourself",
  UPLOAD_PHOTO: "Upload a photo",
  SELECT_THEME: "Select Theme",
  CHOOSE_LOOK_FOR_CARD: "Choose a look for your digital card.",
  SELECTED: "Selected",
  NEW_PROFILE: "New Profile",
  EDIT_PROFILE: "Edit Profile",
  PREVIEW: "preview",
  SAVE: "save",
  DISPLAY: "Display",
  INFORMATION: "Information",
  SOCIAL: "Social",
  SETUP_PROFILE: "Setup Profile",
  SKIP: "Skip",
  FINISH_SETUP: "Finish Setup",
  NEXT: "Next",
  SETTINGS: "Settings",
  DONE: "Done",
  CHOOSE_TEMPLATE: "Choose Template",
  FONT_SETTINGS: "Font Settings",
  FONT_FAMILY: "Font Family",
  FONT_STYLE: "Font Style",
  COLOR_CUSTOMIZATION: "Color Customization",
  PERSONAL_INFORMATION: "Personal Information",
  ENTER_YOUR_FIRST_NAME: "Enter your first name",
  ENTER_YOUR_LAST_NAME: "Enter your last name",
  MOBILE: "Mobile",
  ADDRESS: "Address",
  ENTER_COMPANY_NAME: "Enter company name",
  COMPANY_INFORMATION: "Company Information",
  COMPANY_NAME: "Company Name",
  COMPANY_ADDRESS: "Company Address",
  COMPANY_EMAIL: "Company Email",
  COMPANY_PHONE: "Company Phone",
  ADDITIONAL_LOCATIONS: "Additional Locations",
  ADD_LOCATION: "Add Location",
  NO_ADDITIONAL_LOCATIONS_ADDED: "No additional locations added",
  ENTER_LOCATION_ADDRESS: "Enter location address",
  PHONE: "Phone",
  PRODUCTS_AND_SERVICES: "Products & Services",
  ADD_PRODUCT_SERVICE: "Add Product/Service",
  NO_PRODUCTS_SERVICES_ADDED: "No products/services added",
  KEYWORDS_CATEGORIES: "Keywords (Categories)",
  DESCRIBE_YOUR_PRODUCT_SERVICE: "Describe your product or service",
  LINKS: "Links",
  SOCIAL_MEDIA_LINKS: "Social Media Links",
  TAP_TO_ADD_SOCIAL_MEDIA_PROFILES: "Tap to add social media profiles",
  YOUR_SOCIAL_LINKS: "Your Social Links",
  AVAILABLE_PLATFORMS: "Available Platforms",
  ENTER_COMPLETE_URLS:
      "Enter complete URLs including https:// for best results",
  CONNECTED_WITH_ME: "Connected with me",
  DIRECTORY: "Directory",
  CONTACTS: "Contacts",
  GROUPS: "Groups",
};

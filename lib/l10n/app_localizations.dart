import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en')
  ];

  /// No description provided for @vip.
  ///
  /// In en, this message translates to:
  /// **'VIP'**
  String get vip;

  /// No description provided for @saveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save Draft'**
  String get saveDraft;

  /// No description provided for @submitForApproval.
  ///
  /// In en, this message translates to:
  /// **'Submit for Approval'**
  String get submitForApproval;

  /// No description provided for @totalLossAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Loss Amount'**
  String get totalLossAmount;

  /// No description provided for @damagedProducts.
  ///
  /// In en, this message translates to:
  /// **'Damaged Products'**
  String get damagedProducts;

  /// No description provided for @damageDate.
  ///
  /// In en, this message translates to:
  /// **'Damage Date'**
  String get damageDate;

  /// No description provided for @writeHere.
  ///
  /// In en, this message translates to:
  /// **'Write here...'**
  String get writeHere;

  /// No description provided for @draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draft;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @enterYourFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter Your Full Name'**
  String get enterYourFullName;

  /// No description provided for @basicInformation.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get basicInformation;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @editSupplier.
  ///
  /// In en, this message translates to:
  /// **'Edit supplier'**
  String get editSupplier;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @opening.
  ///
  /// In en, this message translates to:
  /// **'Opening'**
  String get opening;

  /// No description provided for @current.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get current;

  /// No description provided for @supplierId.
  ///
  /// In en, this message translates to:
  /// **'Supplier ID'**
  String get supplierId;

  /// No description provided for @paymentTerms.
  ///
  /// In en, this message translates to:
  /// **'Payment Terms'**
  String get paymentTerms;

  /// No description provided for @supplierDetails.
  ///
  /// In en, this message translates to:
  /// **'Supplier Details'**
  String get supplierDetails;

  /// No description provided for @selectBrand.
  ///
  /// In en, this message translates to:
  /// **'Select Brand'**
  String get selectBrand;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose File'**
  String get chooseFile;

  /// No description provided for @tapToUpload.
  ///
  /// In en, this message translates to:
  /// **'Tap to upload'**
  String get tapToUpload;

  /// No description provided for @alertThreshold.
  ///
  /// In en, this message translates to:
  /// **'Alert Threshold'**
  String get alertThreshold;

  /// No description provided for @productImage.
  ///
  /// In en, this message translates to:
  /// **'Product Image'**
  String get productImage;

  /// No description provided for @taxRate.
  ///
  /// In en, this message translates to:
  /// **'Tax Rate'**
  String get taxRate;

  /// No description provided for @taxType.
  ///
  /// In en, this message translates to:
  /// **'Tax Type'**
  String get taxType;

  /// No description provided for @selectUnit.
  ///
  /// In en, this message translates to:
  /// **'Select Unit'**
  String get selectUnit;

  /// No description provided for @pleaseSelectUnit.
  ///
  /// In en, this message translates to:
  /// **'Please Select a Unit'**
  String get pleaseSelectUnit;

  /// No description provided for @noBrand.
  ///
  /// In en, this message translates to:
  /// **'No Brand'**
  String get noBrand;

  /// No description provided for @scan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scan;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add Product'**
  String get addProduct;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit Product'**
  String get editProduct;

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of Stock'**
  String get outOfStock;

  /// No description provided for @editBrand.
  ///
  /// In en, this message translates to:
  /// **'Edit Brand'**
  String get editBrand;

  /// No description provided for @addBrand.
  ///
  /// In en, this message translates to:
  /// **'Add Brand'**
  String get addBrand;

  /// No description provided for @brandName.
  ///
  /// In en, this message translates to:
  /// **'Brand Name'**
  String get brandName;

  /// No description provided for @enterBrandName.
  ///
  /// In en, this message translates to:
  /// **'Enter Brand Name'**
  String get enterBrandName;

  /// No description provided for @pleaseEnterABrandName.
  ///
  /// In en, this message translates to:
  /// **'Please Enter A Brand Name'**
  String get pleaseEnterABrandName;

  /// No description provided for @exclusive.
  ///
  /// In en, this message translates to:
  /// **'Exclusive'**
  String get exclusive;

  /// No description provided for @inclusive.
  ///
  /// In en, this message translates to:
  /// **'Inclusive'**
  String get inclusive;

  /// No description provided for @costPrice.
  ///
  /// In en, this message translates to:
  /// **'Cost Price'**
  String get costPrice;

  /// No description provided for @retailPrice.
  ///
  /// In en, this message translates to:
  /// **'Retail Price'**
  String get retailPrice;

  /// No description provided for @wholesalePrice.
  ///
  /// In en, this message translates to:
  /// **'Wholesale Price'**
  String get wholesalePrice;

  /// No description provided for @vipPrice.
  ///
  /// In en, this message translates to:
  /// **'VIP Price'**
  String get vipPrice;

  /// No description provided for @margin.
  ///
  /// In en, this message translates to:
  /// **'Margin'**
  String get margin;

  /// No description provided for @tax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get tax;

  /// No description provided for @sku.
  ///
  /// In en, this message translates to:
  /// **'SKU'**
  String get sku;

  /// No description provided for @barcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get barcode;

  /// No description provided for @currentStock.
  ///
  /// In en, this message translates to:
  /// **'Current Stock'**
  String get currentStock;

  /// No description provided for @minStockLevel.
  ///
  /// In en, this message translates to:
  /// **'Min Stock Level'**
  String get minStockLevel;

  /// No description provided for @openingStock.
  ///
  /// In en, this message translates to:
  /// **'Opening Stock'**
  String get openingStock;

  /// No description provided for @openingValue.
  ///
  /// In en, this message translates to:
  /// **'Opening Value'**
  String get openingValue;

  /// No description provided for @empty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get empty;

  /// No description provided for @pricing.
  ///
  /// In en, this message translates to:
  /// **'Pricing'**
  String get pricing;

  /// No description provided for @lowStock.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get lowStock;

  /// No description provided for @low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// No description provided for @stock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stock;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get addCategory;

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get editCategory;

  /// No description provided for @parentCategory.
  ///
  /// In en, this message translates to:
  /// **'Parent Category'**
  String get parentCategory;

  /// No description provided for @selectParentCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Parent Category'**
  String get selectParentCategory;

  /// No description provided for @noneTopLevel.
  ///
  /// In en, this message translates to:
  /// **'None (top-level)'**
  String get noneTopLevel;

  /// No description provided for @viewProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get viewProfile;

  /// No description provided for @operations.
  ///
  /// In en, this message translates to:
  /// **'OPERATIONS'**
  String get operations;

  /// No description provided for @catalog.
  ///
  /// In en, this message translates to:
  /// **'CATALOG'**
  String get catalog;

  /// No description provided for @stockTransfers.
  ///
  /// In en, this message translates to:
  /// **'Stock Transfers'**
  String get stockTransfers;

  /// No description provided for @salesHistory.
  ///
  /// In en, this message translates to:
  /// **'Sales History'**
  String get salesHistory;

  /// No description provided for @purchases.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get purchases;

  /// No description provided for @damageAndWastage.
  ///
  /// In en, this message translates to:
  /// **'Damage & Wastage'**
  String get damageAndWastage;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @brands.
  ///
  /// In en, this message translates to:
  /// **'Brands'**
  String get brands;

  /// No description provided for @brand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get brand;

  /// No description provided for @units.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get units;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @hasBalance.
  ///
  /// In en, this message translates to:
  /// **'Has balance'**
  String get hasBalance;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @nameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameIsRequired;

  /// No description provided for @skuIsRequired.
  ///
  /// In en, this message translates to:
  /// **'SKU is required'**
  String get skuIsRequired;

  /// No description provided for @phoneIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone is required'**
  String get phoneIsRequired;

  /// No description provided for @internalNotes.
  ///
  /// In en, this message translates to:
  /// **'Internal notes'**
  String get internalNotes;

  /// No description provided for @customerGroup.
  ///
  /// In en, this message translates to:
  /// **'Customer group'**
  String get customerGroup;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddress;

  /// No description provided for @memberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since'**
  String get memberSince;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'NOTES'**
  String get notes;

  /// No description provided for @addCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add customer'**
  String get addCustomer;

  /// No description provided for @editCustomer.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get editCustomer;

  /// No description provided for @creditLimit.
  ///
  /// In en, this message translates to:
  /// **'Credit Limit'**
  String get creditLimit;

  /// No description provided for @limit.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get limit;

  /// No description provided for @dueAmount.
  ///
  /// In en, this message translates to:
  /// **'Due Amount'**
  String get dueAmount;

  /// No description provided for @loyaltyPoints.
  ///
  /// In en, this message translates to:
  /// **'Loyalty Pts'**
  String get loyaltyPoints;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetails;

  /// No description provided for @areYouSureYouWantToExecuteThisAction.
  ///
  /// In en, this message translates to:
  /// **'Are you sure? Do you want to execute this action?'**
  String get areYouSureYouWantToExecuteThisAction;

  /// No description provided for @retail.
  ///
  /// In en, this message translates to:
  /// **'Retail'**
  String get retail;

  /// No description provided for @wholesale.
  ///
  /// In en, this message translates to:
  /// **'Wholesale'**
  String get wholesale;

  /// No description provided for @suppliers.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get suppliers;

  /// No description provided for @addNew.
  ///
  /// In en, this message translates to:
  /// **'Add new'**
  String get addNew;

  /// No description provided for @ok_caps.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok_caps;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT'**
  String get account;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'PREFERENCES'**
  String get preferences;

  /// No description provided for @onTime.
  ///
  /// In en, this message translates to:
  /// **'On-time'**
  String get onTime;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @pos.
  ///
  /// In en, this message translates to:
  /// **'POS'**
  String get pos;

  /// No description provided for @transfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get transfers;

  /// No description provided for @customers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customers;

  /// No description provided for @questions_caps.
  ///
  /// In en, this message translates to:
  /// **'QUESTIONS'**
  String get questions_caps;

  /// No description provided for @id_caps.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get id_caps;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @defaultBranch.
  ///
  /// In en, this message translates to:
  /// **'Default branch'**
  String get defaultBranch;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @anErrorOccurred.
  ///
  /// In en, this message translates to:
  /// **'An Error Occurred!'**
  String get anErrorOccurred;

  /// No description provided for @okay.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get okay;

  /// No description provided for @january.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get january;

  /// No description provided for @february.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get february;

  /// No description provided for @march.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get march;

  /// No description provided for @april.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get april;

  /// No description provided for @may.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get may;

  /// No description provided for @june.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get june;

  /// No description provided for @july.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get july;

  /// No description provided for @august.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get august;

  /// No description provided for @september.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get september;

  /// No description provided for @october.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get october;

  /// No description provided for @november.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get november;

  /// No description provided for @december.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get december;

  /// No description provided for @holidayCalender.
  ///
  /// In en, this message translates to:
  /// **'Holiday Calender'**
  String get holidayCalender;

  /// No description provided for @createMeeting.
  ///
  /// In en, this message translates to:
  /// **'Create Meeting'**
  String get createMeeting;

  /// No description provided for @mon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get mon;

  /// No description provided for @tue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get tue;

  /// No description provided for @wed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get wed;

  /// No description provided for @thu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get thu;

  /// No description provided for @fri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get fri;

  /// No description provided for @sat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get sat;

  /// No description provided for @sun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get sun;

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// No description provided for @oneDayHoliday.
  ///
  /// In en, this message translates to:
  /// **'1 Day Holiday'**
  String get oneDayHoliday;

  /// No description provided for @selectMonthYear.
  ///
  /// In en, this message translates to:
  /// **'Select Month & Year'**
  String get selectMonthYear;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @noEventsForSelectedDate.
  ///
  /// In en, this message translates to:
  /// **'No events for selected date'**
  String get noEventsForSelectedDate;

  /// No description provided for @allEvents.
  ///
  /// In en, this message translates to:
  /// **'All Events'**
  String get allEvents;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @eventsOn.
  ///
  /// In en, this message translates to:
  /// **'Events on'**
  String get eventsOn;

  /// No description provided for @meetingTitle.
  ///
  /// In en, this message translates to:
  /// **'Meeting Title'**
  String get meetingTitle;

  /// No description provided for @enterMeetingTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter meeting title'**
  String get enterMeetingTitle;

  /// No description provided for @eventDate.
  ///
  /// In en, this message translates to:
  /// **'Event Date'**
  String get eventDate;

  /// No description provided for @selectTime.
  ///
  /// In en, this message translates to:
  /// **'Select Time'**
  String get selectTime;

  /// No description provided for @selectEmployee.
  ///
  /// In en, this message translates to:
  /// **'Select Employee'**
  String get selectEmployee;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @typeYourKeyword.
  ///
  /// In en, this message translates to:
  /// **'Type your Keyword'**
  String get typeYourKeyword;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @totalLeave.
  ///
  /// In en, this message translates to:
  /// **'Total leave'**
  String get totalLeave;

  /// No description provided for @leaveLeft.
  ///
  /// In en, this message translates to:
  /// **'Leave Left'**
  String get leaveLeft;

  /// No description provided for @leaveTaken.
  ///
  /// In en, this message translates to:
  /// **'Leave taken'**
  String get leaveTaken;

  /// No description provided for @applyLeave.
  ///
  /// In en, this message translates to:
  /// **'Apply Leave'**
  String get applyLeave;

  /// No description provided for @leaveHistory.
  ///
  /// In en, this message translates to:
  /// **'Leave History'**
  String get leaveHistory;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @offDays.
  ///
  /// In en, this message translates to:
  /// **'Off Days'**
  String get offDays;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reason;

  /// No description provided for @attachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachments;

  /// No description provided for @meetings.
  ///
  /// In en, this message translates to:
  /// **'Meetings'**
  String get meetings;

  /// No description provided for @joinNow.
  ///
  /// In en, this message translates to:
  /// **'Join Now'**
  String get joinNow;

  /// No description provided for @openCalendarDialog.
  ///
  /// In en, this message translates to:
  /// **'Open Calendar Dialog'**
  String get openCalendarDialog;

  /// No description provided for @openScrollCalendarDialog.
  ///
  /// In en, this message translates to:
  /// **'Open Scroll Calendar Dialog'**
  String get openScrollCalendarDialog;

  /// No description provided for @singleDatePicker.
  ///
  /// In en, this message translates to:
  /// **'Single Date Picker'**
  String get singleDatePicker;

  /// No description provided for @selections.
  ///
  /// In en, this message translates to:
  /// **'Selection(s)'**
  String get selections;

  /// No description provided for @scrollSingleDatePicker.
  ///
  /// In en, this message translates to:
  /// **'Scroll Single Date Picker'**
  String get scrollSingleDatePicker;

  /// No description provided for @multiDatePicker.
  ///
  /// In en, this message translates to:
  /// **'Multi Date Picker'**
  String get multiDatePicker;

  /// No description provided for @scrollMultiDatePicker.
  ///
  /// In en, this message translates to:
  /// **'Scroll Multi Date Picker'**
  String get scrollMultiDatePicker;

  /// No description provided for @rangeDatePicker.
  ///
  /// In en, this message translates to:
  /// **'Range Date Picker'**
  String get rangeDatePicker;

  /// No description provided for @scrollRangeDatePicker.
  ///
  /// In en, this message translates to:
  /// **'Scroll Range Date Picker'**
  String get scrollRangeDatePicker;

  /// No description provided for @datePickerWithActionButtons.
  ///
  /// In en, this message translates to:
  /// **'Date Picker With Action Buttons'**
  String get datePickerWithActionButtons;

  /// No description provided for @projectPlanningMeeting.
  ///
  /// In en, this message translates to:
  /// **'Project Planning Meeting'**
  String get projectPlanningMeeting;

  /// No description provided for @clientPresentation.
  ///
  /// In en, this message translates to:
  /// **'Client Presentation'**
  String get clientPresentation;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'time'**
  String get time;

  /// No description provided for @timesheetEntry.
  ///
  /// In en, this message translates to:
  /// **'Timesheet Entry'**
  String get timesheetEntry;

  /// No description provided for @selectShift.
  ///
  /// In en, this message translates to:
  /// **'Select Shift'**
  String get selectShift;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get selectDate;

  /// No description provided for @form.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get form;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @addNewTasks.
  ///
  /// In en, this message translates to:
  /// **'Add New Tasks'**
  String get addNewTasks;

  /// No description provided for @typeYourDescription.
  ///
  /// In en, this message translates to:
  /// **'Type your description'**
  String get typeYourDescription;

  /// No description provided for @yourTasksForToday.
  ///
  /// In en, this message translates to:
  /// **'Your Tasks for Today'**
  String get yourTasksForToday;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @medicalLeave.
  ///
  /// In en, this message translates to:
  /// **'Medical Leave'**
  String get medicalLeave;

  /// No description provided for @casualLeave.
  ///
  /// In en, this message translates to:
  /// **'Casual Leave'**
  String get casualLeave;

  /// No description provided for @earnedLeave.
  ///
  /// In en, this message translates to:
  /// **'Earned Leave'**
  String get earnedLeave;

  /// No description provided for @maternityLeave.
  ///
  /// In en, this message translates to:
  /// **'Maternity Leave'**
  String get maternityLeave;

  /// No description provided for @paternityLeave.
  ///
  /// In en, this message translates to:
  /// **'Paternity Leave'**
  String get paternityLeave;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @enterTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Title'**
  String get enterTitle;

  /// No description provided for @leaveType.
  ///
  /// In en, this message translates to:
  /// **'Leave Type'**
  String get leaveType;

  /// No description provided for @selectLeaveType.
  ///
  /// In en, this message translates to:
  /// **'Select Leave Type'**
  String get selectLeaveType;

  /// No description provided for @delete1File.
  ///
  /// In en, this message translates to:
  /// **'Delete 1 file?'**
  String get delete1File;

  /// No description provided for @areYouSureYouWantToDeleteThis.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this?'**
  String get areYouSureYouWantToDeleteThis;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @leaveAppliedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Leave applied successfully!'**
  String get leaveAppliedSuccessfully;

  /// No description provided for @yourLeaveHasBeenAppliedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Your Leave has been  applied successfully'**
  String get yourLeaveHasBeenAppliedSuccessfully;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @assets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get assets;

  /// No description provided for @addNewAssets.
  ///
  /// In en, this message translates to:
  /// **'Add New Assets'**
  String get addNewAssets;

  /// No description provided for @assetsName.
  ///
  /// In en, this message translates to:
  /// **'Assets Name'**
  String get assetsName;

  /// No description provided for @enterAssetsName.
  ///
  /// In en, this message translates to:
  /// **'Enter Assets Name'**
  String get enterAssetsName;

  /// No description provided for @selectStatus.
  ///
  /// In en, this message translates to:
  /// **'Select Status'**
  String get selectStatus;

  /// No description provided for @noInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get noInternetConnection;

  /// No description provided for @assignFor.
  ///
  /// In en, this message translates to:
  /// **'Assign for'**
  String get assignFor;

  /// No description provided for @assign.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get assign;

  /// No description provided for @unassign.
  ///
  /// In en, this message translates to:
  /// **'Unassign'**
  String get unassign;

  /// No description provided for @assetName.
  ///
  /// In en, this message translates to:
  /// **'Asset Name'**
  String get assetName;

  /// No description provided for @enterAssetName.
  ///
  /// In en, this message translates to:
  /// **'Enter asset name'**
  String get enterAssetName;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @assignedStaff.
  ///
  /// In en, this message translates to:
  /// **'Assigned Staff'**
  String get assignedStaff;

  /// No description provided for @assignAsset.
  ///
  /// In en, this message translates to:
  /// **'Assign Asset'**
  String get assignAsset;

  /// No description provided for @branches.
  ///
  /// In en, this message translates to:
  /// **'Branches'**
  String get branches;

  /// No description provided for @noBranchesFound.
  ///
  /// In en, this message translates to:
  /// **'No branches found'**
  String get noBranchesFound;

  /// No description provided for @branch.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get branch;

  /// No description provided for @addEvent.
  ///
  /// In en, this message translates to:
  /// **'Add event'**
  String get addEvent;

  /// No description provided for @caseCategory.
  ///
  /// In en, this message translates to:
  /// **'Case Category'**
  String get caseCategory;

  /// No description provided for @noCategoriesFound.
  ///
  /// In en, this message translates to:
  /// **'No categories found'**
  String get noCategoriesFound;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @numberOfCases.
  ///
  /// In en, this message translates to:
  /// **'Number of Cases'**
  String get numberOfCases;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @deleteTeam.
  ///
  /// In en, this message translates to:
  /// **'Delete Team'**
  String get deleteTeam;

  /// No description provided for @thisActionCannotBeUndone.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone. Do you want to continue?'**
  String get thisActionCannotBeUndone;

  /// No description provided for @caseCategoryDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Case category deleted successfully'**
  String get caseCategoryDeletedSuccessfully;

  /// No description provided for @failedToDeleteCaseCategory.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete case category'**
  String get failedToDeleteCaseCategory;

  /// No description provided for @filterOptionsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Filter Options (Coming Soon)'**
  String get filterOptionsComingSoon;

  /// No description provided for @createCaseCategory.
  ///
  /// In en, this message translates to:
  /// **'Create Case Category'**
  String get createCaseCategory;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get categoryName;

  /// No description provided for @enterCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Enter Category Name'**
  String get enterCategoryName;

  /// No description provided for @pleaseEnterACategoryName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a category name'**
  String get pleaseEnterACategoryName;

  /// No description provided for @caseCategoryCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Case category created successfully'**
  String get caseCategoryCreatedSuccessfully;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @updateCaseCategory.
  ///
  /// In en, this message translates to:
  /// **'Update Case Category'**
  String get updateCaseCategory;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @writeYourMessage.
  ///
  /// In en, this message translates to:
  /// **'Write your message...'**
  String get writeYourMessage;

  /// No description provided for @cases.
  ///
  /// In en, this message translates to:
  /// **'Cases'**
  String get cases;

  /// No description provided for @noCasesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No cases available'**
  String get noCasesAvailable;

  /// No description provided for @userName.
  ///
  /// In en, this message translates to:
  /// **'User Name'**
  String get userName;

  /// No description provided for @caseDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Case deleted successfully'**
  String get caseDeletedSuccessfully;

  /// No description provided for @failedToDeleteCase.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete case'**
  String get failedToDeleteCase;

  /// No description provided for @caseCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Case created successfully!'**
  String get caseCreatedSuccessfully;

  /// No description provided for @failedToCreateCase.
  ///
  /// In en, this message translates to:
  /// **'Failed to create case'**
  String get failedToCreateCase;

  /// No description provided for @createCase.
  ///
  /// In en, this message translates to:
  /// **'Create Case'**
  String get createCase;

  /// No description provided for @subject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subject;

  /// No description provided for @enterSubject.
  ///
  /// In en, this message translates to:
  /// **'Enter Subject'**
  String get enterSubject;

  /// No description provided for @pleaseEnterSubject.
  ///
  /// In en, this message translates to:
  /// **'Please enter subject'**
  String get pleaseEnterSubject;

  /// No description provided for @message.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// No description provided for @enterMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter Message'**
  String get enterMessage;

  /// No description provided for @pleaseEnterMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter message'**
  String get pleaseEnterMessage;

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get selectCategory;

  /// No description provided for @pleaseSelectACategory.
  ///
  /// In en, this message translates to:
  /// **'Please select a category'**
  String get pleaseSelectACategory;

  /// No description provided for @selectPriority.
  ///
  /// In en, this message translates to:
  /// **'Select Priority'**
  String get selectPriority;

  /// No description provided for @pleaseSelectAPriority.
  ///
  /// In en, this message translates to:
  /// **'Please select a priority'**
  String get pleaseSelectAPriority;

  /// No description provided for @caseUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Case updated successfully!'**
  String get caseUpdatedSuccessfully;

  /// No description provided for @failedToUpdateCase.
  ///
  /// In en, this message translates to:
  /// **'Failed to update case'**
  String get failedToUpdateCase;

  /// No description provided for @updateCase.
  ///
  /// In en, this message translates to:
  /// **'Update Case'**
  String get updateCase;

  /// No description provided for @marks.
  ///
  /// In en, this message translates to:
  /// **'Marks'**
  String get marks;

  /// No description provided for @submitMarks.
  ///
  /// In en, this message translates to:
  /// **'Submit Marks'**
  String get submitMarks;

  /// No description provided for @assignments.
  ///
  /// In en, this message translates to:
  /// **'assignments'**
  String get assignments;

  /// No description provided for @lessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get lessons;

  /// No description provided for @quiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get quiz;

  /// No description provided for @numberOfSubmission.
  ///
  /// In en, this message translates to:
  /// **'Number of Submission'**
  String get numberOfSubmission;

  /// No description provided for @students.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get students;

  /// No description provided for @deadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get deadline;

  /// No description provided for @courseTitle.
  ///
  /// In en, this message translates to:
  /// **'Course Title'**
  String get courseTitle;

  /// No description provided for @shortDescription.
  ///
  /// In en, this message translates to:
  /// **'Short Description'**
  String get shortDescription;

  /// No description provided for @courseLevel.
  ///
  /// In en, this message translates to:
  /// **'Course Level'**
  String get courseLevel;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @addNewSection.
  ///
  /// In en, this message translates to:
  /// **'Add New Section'**
  String get addNewSection;

  /// No description provided for @addNewLesson.
  ///
  /// In en, this message translates to:
  /// **'Add New Lesson'**
  String get addNewLesson;

  /// No description provided for @thumbnail.
  ///
  /// In en, this message translates to:
  /// **'Thumbnail'**
  String get thumbnail;

  /// No description provided for @selectYourThumbnail.
  ///
  /// In en, this message translates to:
  /// **'Select your Thumbnail'**
  String get selectYourThumbnail;

  /// No description provided for @banner.
  ///
  /// In en, this message translates to:
  /// **'Banner'**
  String get banner;

  /// No description provided for @selectYourBanner.
  ///
  /// In en, this message translates to:
  /// **'Select your Banner'**
  String get selectYourBanner;

  /// No description provided for @maximumFileSizeAllowedIs20MB.
  ///
  /// In en, this message translates to:
  /// **'Maximum file size allowed is 20MB'**
  String get maximumFileSizeAllowedIs20MB;

  /// No description provided for @previewVideoLink.
  ///
  /// In en, this message translates to:
  /// **'Preview Video Link'**
  String get previewVideoLink;

  /// No description provided for @courseDetails.
  ///
  /// In en, this message translates to:
  /// **'Course Details'**
  String get courseDetails;

  /// No description provided for @curriculum.
  ///
  /// In en, this message translates to:
  /// **'Curriculum'**
  String get curriculum;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @courses.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get courses;

  /// No description provided for @sections.
  ///
  /// In en, this message translates to:
  /// **'Sections'**
  String get sections;

  /// No description provided for @editCourse.
  ///
  /// In en, this message translates to:
  /// **'Edit Course'**
  String get editCourse;

  /// No description provided for @media.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get media;

  /// No description provided for @department.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get department;

  /// No description provided for @departments.
  ///
  /// In en, this message translates to:
  /// **'Departments'**
  String get departments;

  /// No description provided for @noDepartmentsFound.
  ///
  /// In en, this message translates to:
  /// **'No departments found'**
  String get noDepartmentsFound;

  /// No description provided for @employeeCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Employee created successfully!'**
  String get employeeCreatedSuccessfully;

  /// No description provided for @failedToCreateEmployee.
  ///
  /// In en, this message translates to:
  /// **'Failed to create employee'**
  String get failedToCreateEmployee;

  /// No description provided for @createEmployee.
  ///
  /// In en, this message translates to:
  /// **'Create Employee'**
  String get createEmployee;

  /// No description provided for @employeeName.
  ///
  /// In en, this message translates to:
  /// **'Employee Name'**
  String get employeeName;

  /// No description provided for @enterEmployeeName.
  ///
  /// In en, this message translates to:
  /// **'Enter Employee Name'**
  String get enterEmployeeName;

  /// No description provided for @pleaseEnterEmployeeName.
  ///
  /// In en, this message translates to:
  /// **'Please enter employee name'**
  String get pleaseEnterEmployeeName;

  /// No description provided for @employeeEmail.
  ///
  /// In en, this message translates to:
  /// **'Employee Email'**
  String get employeeEmail;

  /// No description provided for @enterEmployeeEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter Employee Email'**
  String get enterEmployeeEmail;

  /// No description provided for @pleaseEnterEmployeeEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter employee email'**
  String get pleaseEnterEmployeeEmail;

  /// No description provided for @enterValidEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get enterValidEmailAddress;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter Password'**
  String get enterPassword;

  /// No description provided for @pleaseEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter password'**
  String get pleaseEnterPassword;

  /// No description provided for @passwordAndSecurity.
  ///
  /// In en, this message translates to:
  /// **'Password & security'**
  String get passwordAndSecurity;

  /// No description provided for @selectRole.
  ///
  /// In en, this message translates to:
  /// **'Select Role'**
  String get selectRole;

  /// No description provided for @pleaseSelectRole.
  ///
  /// In en, this message translates to:
  /// **'Please select a role'**
  String get pleaseSelectRole;

  /// No description provided for @selectBranch.
  ///
  /// In en, this message translates to:
  /// **'Select Branch'**
  String get selectBranch;

  /// No description provided for @pleaseSelectBranch.
  ///
  /// In en, this message translates to:
  /// **'Please select a branch'**
  String get pleaseSelectBranch;

  /// No description provided for @selectDepartment.
  ///
  /// In en, this message translates to:
  /// **'Select Department'**
  String get selectDepartment;

  /// No description provided for @pleaseSelectDepartment.
  ///
  /// In en, this message translates to:
  /// **'Please select a department'**
  String get pleaseSelectDepartment;

  /// No description provided for @employeePhoto.
  ///
  /// In en, this message translates to:
  /// **'Employee Photo'**
  String get employeePhoto;

  /// No description provided for @selectEmployeePhoto.
  ///
  /// In en, this message translates to:
  /// **'Select employee photo'**
  String get selectEmployeePhoto;

  /// No description provided for @photoSelected.
  ///
  /// In en, this message translates to:
  /// **'Photo selected'**
  String get photoSelected;

  /// No description provided for @employeeManage.
  ///
  /// In en, this message translates to:
  /// **'Employee Manage'**
  String get employeeManage;

  /// No description provided for @noDept.
  ///
  /// In en, this message translates to:
  /// **'No Dept'**
  String get noDept;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @end.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get end;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @na.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get na;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @deleteEmployee.
  ///
  /// In en, this message translates to:
  /// **'Delete Employee'**
  String get deleteEmployee;

  /// No description provided for @employeeDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Employee deleted successfully'**
  String get employeeDeletedSuccessfully;

  /// No description provided for @failedToDeleteEmployee.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete employee'**
  String get failedToDeleteEmployee;

  /// No description provided for @employeeUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Employee updated successfully!'**
  String get employeeUpdatedSuccessfully;

  /// No description provided for @failedToUpdateEmployee.
  ///
  /// In en, this message translates to:
  /// **'Failed to update employee'**
  String get failedToUpdateEmployee;

  /// No description provided for @updateEmployee.
  ///
  /// In en, this message translates to:
  /// **'Update Employee'**
  String get updateEmployee;

  /// No description provided for @currentPhoto.
  ///
  /// In en, this message translates to:
  /// **'Current photo'**
  String get currentPhoto;

  /// No description provided for @leaveApplicationSettings.
  ///
  /// In en, this message translates to:
  /// **'Leave Application Settings'**
  String get leaveApplicationSettings;

  /// No description provided for @applicationSubmission.
  ///
  /// In en, this message translates to:
  /// **'Application Submission'**
  String get applicationSubmission;

  /// No description provided for @roles.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get roles;

  /// No description provided for @leavePolicy.
  ///
  /// In en, this message translates to:
  /// **'Leave Policy'**
  String get leavePolicy;

  /// No description provided for @leaveApplication.
  ///
  /// In en, this message translates to:
  /// **'Leave Application'**
  String get leaveApplication;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @accepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get accepted;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @noDataFound.
  ///
  /// In en, this message translates to:
  /// **'No data found'**
  String get noDataFound;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved;

  /// No description provided for @createNotice.
  ///
  /// In en, this message translates to:
  /// **'Create Notice'**
  String get createNotice;

  /// No description provided for @pleaseFillAllFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill all fields'**
  String get pleaseFillAllFields;

  /// No description provided for @noticeCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Notice created successfully'**
  String get noticeCreatedSuccessfully;

  /// No description provided for @noticeboard.
  ///
  /// In en, this message translates to:
  /// **'Noticeboard'**
  String get noticeboard;

  /// No description provided for @noNoticesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No notices available.'**
  String get noNoticesAvailable;

  /// No description provided for @published.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get published;

  /// No description provided for @notice.
  ///
  /// In en, this message translates to:
  /// **'Notice'**
  String get notice;

  /// No description provided for @publishedOn.
  ///
  /// In en, this message translates to:
  /// **'Published on'**
  String get publishedOn;

  /// No description provided for @deleteNotice.
  ///
  /// In en, this message translates to:
  /// **'Delete Notice'**
  String get deleteNotice;

  /// No description provided for @noticeDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Notice deleted successfully'**
  String get noticeDeletedSuccessfully;

  /// No description provided for @failedToDeleteNotice.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete notice'**
  String get failedToDeleteNotice;

  /// No description provided for @updateNotice.
  ///
  /// In en, this message translates to:
  /// **'Update Notice'**
  String get updateNotice;

  /// No description provided for @noticeUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Notice updated successfully'**
  String get noticeUpdatedSuccessfully;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @totalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmount;

  /// No description provided for @createPayslip.
  ///
  /// In en, this message translates to:
  /// **'Create Payslip'**
  String get createPayslip;

  /// No description provided for @payDate.
  ///
  /// In en, this message translates to:
  /// **'Pay Date'**
  String get payDate;

  /// No description provided for @basicSalary.
  ///
  /// In en, this message translates to:
  /// **'Basic Salary'**
  String get basicSalary;

  /// No description provided for @earning.
  ///
  /// In en, this message translates to:
  /// **'Earning'**
  String get earning;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @addMoreEarnings.
  ///
  /// In en, this message translates to:
  /// **'Add more earnings'**
  String get addMoreEarnings;

  /// No description provided for @deductions.
  ///
  /// In en, this message translates to:
  /// **'Deductions'**
  String get deductions;

  /// No description provided for @deduction.
  ///
  /// In en, this message translates to:
  /// **'Deduction'**
  String get deduction;

  /// No description provided for @addMoreDeductions.
  ///
  /// In en, this message translates to:
  /// **'Add more deductions'**
  String get addMoreDeductions;

  /// No description provided for @generate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get generate;

  /// No description provided for @payslips.
  ///
  /// In en, this message translates to:
  /// **'Payslips'**
  String get payslips;

  /// No description provided for @noPayslipsFound.
  ///
  /// In en, this message translates to:
  /// **'No payslips found'**
  String get noPayslipsFound;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @disciple.
  ///
  /// In en, this message translates to:
  /// **'Disciple'**
  String get disciple;

  /// No description provided for @skill.
  ///
  /// In en, this message translates to:
  /// **'Skill'**
  String get skill;

  /// No description provided for @manners.
  ///
  /// In en, this message translates to:
  /// **'Manners'**
  String get manners;

  /// No description provided for @communication.
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get communication;

  /// No description provided for @leadership.
  ///
  /// In en, this message translates to:
  /// **'Leadership'**
  String get leadership;

  /// No description provided for @punctual.
  ///
  /// In en, this message translates to:
  /// **'Punctual'**
  String get punctual;

  /// No description provided for @pleaseSelectAnEmployee.
  ///
  /// In en, this message translates to:
  /// **'Please select an employee'**
  String get pleaseSelectAnEmployee;

  /// No description provided for @pleaseSelectADate.
  ///
  /// In en, this message translates to:
  /// **'Please select a date'**
  String get pleaseSelectADate;

  /// No description provided for @pleaseRateAllPerformanceCategories.
  ///
  /// In en, this message translates to:
  /// **'Please rate all performance categories'**
  String get pleaseRateAllPerformanceCategories;

  /// No description provided for @performanceCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Performance created successfully!'**
  String get performanceCreatedSuccessfully;

  /// No description provided for @failedToCreatePerformance.
  ///
  /// In en, this message translates to:
  /// **'Failed to create performance'**
  String get failedToCreatePerformance;

  /// No description provided for @createPerformanceEvaluation.
  ///
  /// In en, this message translates to:
  /// **'Create Performance Evaluation'**
  String get createPerformanceEvaluation;

  /// No description provided for @performanceRatings.
  ///
  /// In en, this message translates to:
  /// **'Performance Ratings'**
  String get performanceRatings;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @writeYourObservation.
  ///
  /// In en, this message translates to:
  /// **'Write your observation...'**
  String get writeYourObservation;

  /// No description provided for @employeeId.
  ///
  /// In en, this message translates to:
  /// **'Employee ID'**
  String get employeeId;

  /// No description provided for @noNoteAvailableForThisEmployee.
  ///
  /// In en, this message translates to:
  /// **'No note available for this employee.'**
  String get noNoteAvailableForThisEmployee;

  /// No description provided for @incident.
  ///
  /// In en, this message translates to:
  /// **'Incident'**
  String get incident;

  /// No description provided for @noIncidentRecordFound.
  ///
  /// In en, this message translates to:
  /// **'No incident record found.'**
  String get noIncidentRecordFound;

  /// No description provided for @noPerformanceDataFound.
  ///
  /// In en, this message translates to:
  /// **'No performance data found'**
  String get noPerformanceDataFound;

  /// No description provided for @noDesignation.
  ///
  /// In en, this message translates to:
  /// **'No designation'**
  String get noDesignation;

  /// No description provided for @deletePerformance.
  ///
  /// In en, this message translates to:
  /// **'Delete Performance'**
  String get deletePerformance;

  /// No description provided for @performanceDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Performance deleted successfully'**
  String get performanceDeletedSuccessfully;

  /// No description provided for @failedToDeletePerformance.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete performance'**
  String get failedToDeletePerformance;

  /// No description provided for @recordIncidents.
  ///
  /// In en, this message translates to:
  /// **'Record Incidents'**
  String get recordIncidents;

  /// No description provided for @noRolesFound.
  ///
  /// In en, this message translates to:
  /// **'No roles found'**
  String get noRolesFound;

  /// No description provided for @slug.
  ///
  /// In en, this message translates to:
  /// **'Slug'**
  String get slug;

  /// No description provided for @option.
  ///
  /// In en, this message translates to:
  /// **'Option'**
  String get option;

  /// No description provided for @surveyJson.
  ///
  /// In en, this message translates to:
  /// **'Survey JSON'**
  String get surveyJson;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @question.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get question;

  /// No description provided for @removeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove question'**
  String get removeQuestion;

  /// No description provided for @bold.
  ///
  /// In en, this message translates to:
  /// **'Bold (wrap in **text**)'**
  String get bold;

  /// No description provided for @italic.
  ///
  /// In en, this message translates to:
  /// **'Italic (wrap in *text*)'**
  String get italic;

  /// No description provided for @underline.
  ///
  /// In en, this message translates to:
  /// **'Underline (wrap in __text__)'**
  String get underline;

  /// No description provided for @addLinkPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Add link placeholder'**
  String get addLinkPlaceholder;

  /// No description provided for @multipleChoice.
  ///
  /// In en, this message translates to:
  /// **'Multiple Choice'**
  String get multipleChoice;

  /// No description provided for @shortAnswer.
  ///
  /// In en, this message translates to:
  /// **'Short Answer'**
  String get shortAnswer;

  /// No description provided for @writeYourQuestion.
  ///
  /// In en, this message translates to:
  /// **'Write your question'**
  String get writeYourQuestion;

  /// No description provided for @addOption.
  ///
  /// In en, this message translates to:
  /// **'Add option'**
  String get addOption;

  /// No description provided for @duplicateQuestion.
  ///
  /// In en, this message translates to:
  /// **'Duplicate question'**
  String get duplicateQuestion;

  /// No description provided for @deleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete question'**
  String get deleteQuestion;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @removeOption.
  ///
  /// In en, this message translates to:
  /// **'Remove option'**
  String get removeOption;

  /// No description provided for @createSurvey.
  ///
  /// In en, this message translates to:
  /// **'Create Survey'**
  String get createSurvey;

  /// No description provided for @addQuestion.
  ///
  /// In en, this message translates to:
  /// **'Add question'**
  String get addQuestion;

  /// No description provided for @addShortAnswerQuestion.
  ///
  /// In en, this message translates to:
  /// **'Add short answer question'**
  String get addShortAnswerQuestion;

  /// No description provided for @imageQuestion.
  ///
  /// In en, this message translates to:
  /// **'Image Question: describe the image'**
  String get imageQuestion;

  /// No description provided for @addImageQuestionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Add image question placeholder'**
  String get addImageQuestionPlaceholder;

  /// No description provided for @videoQuestion.
  ///
  /// In en, this message translates to:
  /// **'Video Question: describe the video'**
  String get videoQuestion;

  /// No description provided for @addVideoQuestionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Add video question placeholder'**
  String get addVideoQuestionPlaceholder;

  /// No description provided for @section.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get section;

  /// No description provided for @addSection.
  ///
  /// In en, this message translates to:
  /// **'Add section'**
  String get addSection;

  /// No description provided for @survey.
  ///
  /// In en, this message translates to:
  /// **'Survey'**
  String get survey;

  /// No description provided for @surveys.
  ///
  /// In en, this message translates to:
  /// **'Surveys'**
  String get surveys;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @noSurveysFound.
  ///
  /// In en, this message translates to:
  /// **'No surveys found'**
  String get noSurveysFound;

  /// No description provided for @untitledSurvey.
  ///
  /// In en, this message translates to:
  /// **'Untitled Survey'**
  String get untitledSurvey;

  /// No description provided for @questions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get questions;

  /// No description provided for @selectSurveyToViewDetails.
  ///
  /// In en, this message translates to:
  /// **'Select a survey to view details'**
  String get selectSurveyToViewDetails;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @addMembers.
  ///
  /// In en, this message translates to:
  /// **'Add Members'**
  String get addMembers;

  /// No description provided for @selectTeamMembers.
  ///
  /// In en, this message translates to:
  /// **'Select team members'**
  String get selectTeamMembers;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @searchByName.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get searchByName;

  /// No description provided for @createTeam.
  ///
  /// In en, this message translates to:
  /// **'Create Team'**
  String get createTeam;

  /// No description provided for @teamName.
  ///
  /// In en, this message translates to:
  /// **'Team Name'**
  String get teamName;

  /// No description provided for @enterTeamName.
  ///
  /// In en, this message translates to:
  /// **'Enter team name'**
  String get enterTeamName;

  /// No description provided for @pleaseEnterTeamName.
  ///
  /// In en, this message translates to:
  /// **'Please enter Team name'**
  String get pleaseEnterTeamName;

  /// No description provided for @teamCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Team created successfully'**
  String get teamCreatedSuccessfully;

  /// No description provided for @teamDetails.
  ///
  /// In en, this message translates to:
  /// **'Team Details'**
  String get teamDetails;

  /// No description provided for @hasNoMembers.
  ///
  /// In en, this message translates to:
  /// **'Has no members'**
  String get hasNoMembers;

  /// No description provided for @totalMember.
  ///
  /// In en, this message translates to:
  /// **'Total member'**
  String get totalMember;

  /// No description provided for @team.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get team;

  /// No description provided for @teamLead.
  ///
  /// In en, this message translates to:
  /// **'Team Lead'**
  String get teamLead;

  /// No description provided for @teamDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Team deleted successfully'**
  String get teamDeletedSuccessfully;

  /// No description provided for @failedToDeleteTeam.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete team'**
  String get failedToDeleteTeam;

  /// No description provided for @updateTeam.
  ///
  /// In en, this message translates to:
  /// **'Update Team'**
  String get updateTeam;

  /// No description provided for @teamUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Team updated successfully'**
  String get teamUpdatedSuccessfully;

  /// No description provided for @overtime.
  ///
  /// In en, this message translates to:
  /// **'Overtime'**
  String get overtime;

  /// No description provided for @totalHours.
  ///
  /// In en, this message translates to:
  /// **'Total Hours'**
  String get totalHours;

  /// No description provided for @timesheet.
  ///
  /// In en, this message translates to:
  /// **'Timesheet'**
  String get timesheet;

  /// No description provided for @selectDayToViewAttendance.
  ///
  /// In en, this message translates to:
  /// **'Select a day to view attendance'**
  String get selectDayToViewAttendance;

  /// No description provided for @noTimesheetRecordFound.
  ///
  /// In en, this message translates to:
  /// **'No timesheet record found'**
  String get noTimesheetRecordFound;

  /// No description provided for @totalEntries.
  ///
  /// In en, this message translates to:
  /// **'Total Entries'**
  String get totalEntries;

  /// No description provided for @selectEventDate.
  ///
  /// In en, this message translates to:
  /// **'Select Event Date'**
  String get selectEventDate;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @eventTitle.
  ///
  /// In en, this message translates to:
  /// **'Event Title'**
  String get eventTitle;

  /// No description provided for @enterEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter event title'**
  String get enterEventTitle;

  /// No description provided for @addNewReward.
  ///
  /// In en, this message translates to:
  /// **'Add New Reward'**
  String get addNewReward;

  /// No description provided for @rewardName.
  ///
  /// In en, this message translates to:
  /// **'Reward Name'**
  String get rewardName;

  /// No description provided for @enterRewardName.
  ///
  /// In en, this message translates to:
  /// **'Enter Reward Name'**
  String get enterRewardName;

  /// No description provided for @rewardBonus.
  ///
  /// In en, this message translates to:
  /// **'Reward Bonus'**
  String get rewardBonus;

  /// No description provided for @bonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get bonus;

  /// No description provided for @addReward.
  ///
  /// In en, this message translates to:
  /// **'Add Reward'**
  String get addReward;

  /// No description provided for @picked.
  ///
  /// In en, this message translates to:
  /// **'Picked'**
  String get picked;

  /// No description provided for @addPolicy.
  ///
  /// In en, this message translates to:
  /// **'Add Policy'**
  String get addPolicy;

  /// No description provided for @policyName.
  ///
  /// In en, this message translates to:
  /// **'Policy Name'**
  String get policyName;

  /// No description provided for @selectYourReceipts.
  ///
  /// In en, this message translates to:
  /// **'Select your Receipts'**
  String get selectYourReceipts;

  /// No description provided for @adminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get adminDashboard;

  /// No description provided for @apiPages.
  ///
  /// In en, this message translates to:
  /// **'API Pages'**
  String get apiPages;

  /// No description provided for @uiPages.
  ///
  /// In en, this message translates to:
  /// **'UI Pages'**
  String get uiPages;

  /// No description provided for @searchPages.
  ///
  /// In en, this message translates to:
  /// **'Search pages...'**
  String get searchPages;

  /// No description provided for @noPagesFound.
  ///
  /// In en, this message translates to:
  /// **'No pages found'**
  String get noPagesFound;

  /// No description provided for @attendanceReport.
  ///
  /// In en, this message translates to:
  /// **'Attendance Report'**
  String get attendanceReport;

  /// No description provided for @noAttendanceRecordFound.
  ///
  /// In en, this message translates to:
  /// **'No attendance record found'**
  String get noAttendanceRecordFound;

  /// No description provided for @present.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get present;

  /// No description provided for @absent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get absent;

  /// No description provided for @createReward.
  ///
  /// In en, this message translates to:
  /// **'Create Reward'**
  String get createReward;

  /// No description provided for @timePeriod.
  ///
  /// In en, this message translates to:
  /// **'Time Period'**
  String get timePeriod;

  /// No description provided for @badge.
  ///
  /// In en, this message translates to:
  /// **'Badge'**
  String get badge;

  /// No description provided for @enterBadge.
  ///
  /// In en, this message translates to:
  /// **'Enter Badge'**
  String get enterBadge;

  /// No description provided for @createRolesAndPermissions.
  ///
  /// In en, this message translates to:
  /// **'Create Roles & Permissions'**
  String get createRolesAndPermissions;

  /// No description provided for @roleName.
  ///
  /// In en, this message translates to:
  /// **'Role Name'**
  String get roleName;

  /// No description provided for @enterRoleName.
  ///
  /// In en, this message translates to:
  /// **'Enter role name'**
  String get enterRoleName;

  /// No description provided for @addPermissions.
  ///
  /// In en, this message translates to:
  /// **'Add Permissions'**
  String get addPermissions;

  /// No description provided for @writePermissions.
  ///
  /// In en, this message translates to:
  /// **'Write permissions'**
  String get writePermissions;

  /// No description provided for @administratorPermissions.
  ///
  /// In en, this message translates to:
  /// **'Administrator Permissions'**
  String get administratorPermissions;

  /// No description provided for @userManagement.
  ///
  /// In en, this message translates to:
  /// **'User Management'**
  String get userManagement;

  /// No description provided for @financialManagement.
  ///
  /// In en, this message translates to:
  /// **'Financial Management'**
  String get financialManagement;

  /// No description provided for @contentManagement.
  ///
  /// In en, this message translates to:
  /// **'Content Management'**
  String get contentManagement;

  /// No description provided for @reportingManagement.
  ///
  /// In en, this message translates to:
  /// **'Reporting Management'**
  String get reportingManagement;

  /// No description provided for @payrollManagement.
  ///
  /// In en, this message translates to:
  /// **'Payroll Management'**
  String get payrollManagement;

  /// No description provided for @createRoles.
  ///
  /// In en, this message translates to:
  /// **'Create Roles'**
  String get createRoles;

  /// No description provided for @viewOnly.
  ///
  /// In en, this message translates to:
  /// **'View Only'**
  String get viewOnly;

  /// No description provided for @viewAndEditOnly.
  ///
  /// In en, this message translates to:
  /// **'View & Edit Only'**
  String get viewAndEditOnly;

  /// No description provided for @view_suffix.
  ///
  /// In en, this message translates to:
  /// **'_view'**
  String get view_suffix;

  /// No description provided for @edit_suffix.
  ///
  /// In en, this message translates to:
  /// **'_edit'**
  String get edit_suffix;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get welcome;

  /// No description provided for @totalEmployee.
  ///
  /// In en, this message translates to:
  /// **'Total Employee'**
  String get totalEmployee;

  /// No description provided for @late.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get late;

  /// No description provided for @recentLeaveApplication.
  ///
  /// In en, this message translates to:
  /// **'Recent Leave Application'**
  String get recentLeaveApplication;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @allTeams.
  ///
  /// In en, this message translates to:
  /// **'All Teams'**
  String get allTeams;

  /// No description provided for @applyDays.
  ///
  /// In en, this message translates to:
  /// **'Apply Days'**
  String get applyDays;

  /// No description provided for @entryRequest.
  ///
  /// In en, this message translates to:
  /// **'Entry Request'**
  String get entryRequest;

  /// No description provided for @checkIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get checkIn;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get search;

  /// No description provided for @searchFilter.
  ///
  /// In en, this message translates to:
  /// **'Search filter'**
  String get searchFilter;

  /// No description provided for @recentFilter.
  ///
  /// In en, this message translates to:
  /// **'Recent filter'**
  String get recentFilter;

  /// No description provided for @savedFilter.
  ///
  /// In en, this message translates to:
  /// **'Saved filter'**
  String get savedFilter;

  /// No description provided for @noRecentFilters.
  ///
  /// In en, this message translates to:
  /// **'No recent filters'**
  String get noRecentFilters;

  /// No description provided for @noSavedFilters.
  ///
  /// In en, this message translates to:
  /// **'No saved filters'**
  String get noSavedFilters;

  /// No description provided for @saveFilter.
  ///
  /// In en, this message translates to:
  /// **'Save filter'**
  String get saveFilter;

  /// No description provided for @recordsIncident.
  ///
  /// In en, this message translates to:
  /// **'Records Incident'**
  String get recordsIncident;

  /// No description provided for @incidentName.
  ///
  /// In en, this message translates to:
  /// **'Incident Name'**
  String get incidentName;

  /// No description provided for @enterIncidentName.
  ///
  /// In en, this message translates to:
  /// **'Enter Incident Name'**
  String get enterIncidentName;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @reward.
  ///
  /// In en, this message translates to:
  /// **'Reward'**
  String get reward;

  /// No description provided for @rewardList.
  ///
  /// In en, this message translates to:
  /// **'Reward List'**
  String get rewardList;

  /// No description provided for @monthlyYearly.
  ///
  /// In en, this message translates to:
  /// **'Monthly/Yearly'**
  String get monthlyYearly;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @areYouSureYouWantToLogout.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get areYouSureYouWantToLogout;

  /// No description provided for @logoutSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Logout Successfully'**
  String get logoutSuccessfully;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @createAgency.
  ///
  /// In en, this message translates to:
  /// **'Create agency'**
  String get createAgency;

  /// No description provided for @pleaseCreateYourCompanyToStartApp.
  ///
  /// In en, this message translates to:
  /// **'Please create your company to start your app'**
  String get pleaseCreateYourCompanyToStartApp;

  /// No description provided for @subscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscription;

  /// No description provided for @noPackagesFound.
  ///
  /// In en, this message translates to:
  /// **'No packages found'**
  String get noPackagesFound;

  /// No description provided for @companyName.
  ///
  /// In en, this message translates to:
  /// **'Company Name'**
  String get companyName;

  /// No description provided for @enterBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Enter Business name'**
  String get enterBusinessName;

  /// No description provided for @pleaseEnterNameAndSelectPlan.
  ///
  /// In en, this message translates to:
  /// **'Please enter name & select a plan'**
  String get pleaseEnterNameAndSelectPlan;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @rixboHR.
  ///
  /// In en, this message translates to:
  /// **'Rixbo HR'**
  String get rixboHR;

  /// No description provided for @manageYourWorkforceAnywhere.
  ///
  /// In en, this message translates to:
  /// **'Manage Your Workforce Anywhere.'**
  String get manageYourWorkforceAnywhere;

  /// No description provided for @loginWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Login with Email'**
  String get loginWithEmail;

  /// No description provided for @createYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get createYourAccount;

  /// No description provided for @termsAgreement.
  ///
  /// In en, this message translates to:
  /// **'By continuing with the services above, you agree to RIXBO’S terms of service and Privacy policy'**
  String get termsAgreement;

  /// No description provided for @selectYourAgency.
  ///
  /// In en, this message translates to:
  /// **'Select your agency'**
  String get selectYourAgency;

  /// No description provided for @pickAnAgencyAccountToContinue.
  ///
  /// In en, this message translates to:
  /// **'Pick an Agency account to Continue'**
  String get pickAnAgencyAccountToContinue;

  /// No description provided for @continue_text.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continue_text;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'SignUp'**
  String get signUp;

  /// No description provided for @attendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendance;

  /// No description provided for @performance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get performance;

  /// No description provided for @inventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventory;

  /// No description provided for @document.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get document;

  /// No description provided for @payroll.
  ///
  /// In en, this message translates to:
  /// **'Payroll'**
  String get payroll;

  /// No description provided for @employeeManagement.
  ///
  /// In en, this message translates to:
  /// **'Employee Management'**
  String get employeeManagement;

  /// No description provided for @recruitment.
  ///
  /// In en, this message translates to:
  /// **'Recruitment'**
  String get recruitment;

  /// No description provided for @employeeManager.
  ///
  /// In en, this message translates to:
  /// **'Employee Manager'**
  String get employeeManager;

  /// No description provided for @organizationSettings.
  ///
  /// In en, this message translates to:
  /// **'Organization Settings'**
  String get organizationSettings;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @noPageFoundFor.
  ///
  /// In en, this message translates to:
  /// **'No page found for'**
  String get noPageFoundFor;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @dailyOperation.
  ///
  /// In en, this message translates to:
  /// **'Daily Operation'**
  String get dailyOperation;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @checkOut.
  ///
  /// In en, this message translates to:
  /// **'Check out'**
  String get checkOut;

  /// No description provided for @youUpdateProfilePicture.
  ///
  /// In en, this message translates to:
  /// **'You update your profile picture'**
  String get youUpdateProfilePicture;

  /// No description provided for @youJustUpdateProfilePicture.
  ///
  /// In en, this message translates to:
  /// **'You just update your profile picture.'**
  String get youJustUpdateProfilePicture;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just Now'**
  String get justNow;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password Changed'**
  String get passwordChanged;

  /// No description provided for @passwordChangedMessage.
  ///
  /// In en, this message translates to:
  /// **'You’ve completed change the password.'**
  String get passwordChangedMessage;

  /// No description provided for @markAlenAppliedForLeave.
  ///
  /// In en, this message translates to:
  /// **'Mark Alen Applied for Leave'**
  String get markAlenAppliedForLeave;

  /// No description provided for @pleaseAcceptMyLeaveRequest.
  ///
  /// In en, this message translates to:
  /// **'Please accept my leave request.'**
  String get pleaseAcceptMyLeaveRequest;

  /// No description provided for @systemUpdate.
  ///
  /// In en, this message translates to:
  /// **'System Update'**
  String get systemUpdate;

  /// No description provided for @pleaseUpdateToNewestApp.
  ///
  /// In en, this message translates to:
  /// **'Please update to newest app, for get amazing experience.'**
  String get pleaseUpdateToNewestApp;

  /// No description provided for @notification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notification;

  /// No description provided for @reply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get reply;

  /// No description provided for @hideReplies.
  ///
  /// In en, this message translates to:
  /// **'Hide Replies'**
  String get hideReplies;

  /// No description provided for @show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get show;

  /// No description provided for @replies.
  ///
  /// In en, this message translates to:
  /// **'Replies'**
  String get replies;

  /// No description provided for @addComment.
  ///
  /// In en, this message translates to:
  /// **'Add Comment'**
  String get addComment;

  /// No description provided for @noSubLessonsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No sub-lessons available'**
  String get noSubLessonsAvailable;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get locked;

  /// No description provided for @summary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summary;

  /// No description provided for @resources.
  ///
  /// In en, this message translates to:
  /// **'Resources'**
  String get resources;

  /// No description provided for @forum.
  ///
  /// In en, this message translates to:
  /// **'Forum'**
  String get forum;

  /// No description provided for @myCourse.
  ///
  /// In en, this message translates to:
  /// **'My Course'**
  String get myCourse;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @annualLeave.
  ///
  /// In en, this message translates to:
  /// **'Annual Leave'**
  String get annualLeave;

  /// No description provided for @annualLeaveAccrual.
  ///
  /// In en, this message translates to:
  /// **'15–25 days per year, accrued monthly'**
  String get annualLeaveAccrual;

  /// No description provided for @sickLeave.
  ///
  /// In en, this message translates to:
  /// **'Sick Leave'**
  String get sickLeave;

  /// No description provided for @sickLeavePolicy.
  ///
  /// In en, this message translates to:
  /// **'5–10 days per year, with medical certificate requirements'**
  String get sickLeavePolicy;

  /// No description provided for @maternityPaternityLeave.
  ///
  /// In en, this message translates to:
  /// **'Maternity/Paternity Leave'**
  String get maternityPaternityLeave;

  /// No description provided for @paidLeaveNewParents.
  ///
  /// In en, this message translates to:
  /// **'Paid leave for new parents, typically 12–16 weeks'**
  String get paidLeaveNewParents;

  /// No description provided for @bereavementLeave.
  ///
  /// In en, this message translates to:
  /// **'Bereavement Leave'**
  String get bereavementLeave;

  /// No description provided for @bereavementLeavePolicy.
  ///
  /// In en, this message translates to:
  /// **'3–5 days for the loss of an immediate family member'**
  String get bereavementLeavePolicy;

  /// No description provided for @publicHolidays.
  ///
  /// In en, this message translates to:
  /// **'Public Holidays'**
  String get publicHolidays;

  /// No description provided for @paidTimeOffNationalHolidays.
  ///
  /// In en, this message translates to:
  /// **'Paid time off for national holidays'**
  String get paidTimeOffNationalHolidays;

  /// No description provided for @vacationCarryover.
  ///
  /// In en, this message translates to:
  /// **'Vacation Carryover'**
  String get vacationCarryover;

  /// No description provided for @carryOverUnusedVacationDays.
  ///
  /// In en, this message translates to:
  /// **'Ability to carry over unused vacation days to the next year, up to a limit'**
  String get carryOverUnusedVacationDays;

  /// No description provided for @dressCodePolicy.
  ///
  /// In en, this message translates to:
  /// **'Dress Code Policy'**
  String get dressCodePolicy;

  /// No description provided for @remoteWorkPolicy.
  ///
  /// In en, this message translates to:
  /// **'Remote Work Policy'**
  String get remoteWorkPolicy;

  /// No description provided for @attendancePolicy.
  ///
  /// In en, this message translates to:
  /// **'Attendance Policy'**
  String get attendancePolicy;

  /// No description provided for @rewardPolicy.
  ///
  /// In en, this message translates to:
  /// **'Reward Policy'**
  String get rewardPolicy;

  /// No description provided for @workplaceSafetyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Workplace Safety Policy'**
  String get workplaceSafetyPolicy;

  /// No description provided for @dataEncryptionPolicy.
  ///
  /// In en, this message translates to:
  /// **'Data Encryption Policy'**
  String get dataEncryptionPolicy;

  /// No description provided for @paymentPolicy.
  ///
  /// In en, this message translates to:
  /// **'Payment Policy'**
  String get paymentPolicy;

  /// No description provided for @resignPolicy.
  ///
  /// In en, this message translates to:
  /// **'Resign Policy'**
  String get resignPolicy;

  /// No description provided for @policy.
  ///
  /// In en, this message translates to:
  /// **'Policy'**
  String get policy;

  /// No description provided for @workingDays.
  ///
  /// In en, this message translates to:
  /// **'Working Days'**
  String get workingDays;

  /// No description provided for @totalAbsence.
  ///
  /// In en, this message translates to:
  /// **'Total Absence'**
  String get totalAbsence;

  /// No description provided for @paidTime.
  ///
  /// In en, this message translates to:
  /// **'Paid Time'**
  String get paidTime;

  /// No description provided for @documents.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documents;

  /// No description provided for @addNewDocument.
  ///
  /// In en, this message translates to:
  /// **'Add New Document'**
  String get addNewDocument;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @suggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get suggested;

  /// No description provided for @allLanguages.
  ///
  /// In en, this message translates to:
  /// **'All Languages'**
  String get allLanguages;

  /// No description provided for @mySubscription.
  ///
  /// In en, this message translates to:
  /// **'My Subscription'**
  String get mySubscription;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price :'**
  String get price;

  /// No description provided for @paymentType.
  ///
  /// In en, this message translates to:
  /// **'Payment Type'**
  String get paymentType;

  /// No description provided for @startSubscription.
  ///
  /// In en, this message translates to:
  /// **'Start Subscription'**
  String get startSubscription;

  /// No description provided for @nextPayment.
  ///
  /// In en, this message translates to:
  /// **'Next Payment'**
  String get nextPayment;

  /// No description provided for @upgradePlan.
  ///
  /// In en, this message translates to:
  /// **'Upgrade plan'**
  String get upgradePlan;

  /// No description provided for @paymentHistory.
  ///
  /// In en, this message translates to:
  /// **'Payment History'**
  String get paymentHistory;

  /// No description provided for @payment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payment;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @designation.
  ///
  /// In en, this message translates to:
  /// **'Designation'**
  String get designation;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @salary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get salary;

  /// No description provided for @penaltyDeductions.
  ///
  /// In en, this message translates to:
  /// **'Penalty deductions'**
  String get penaltyDeductions;

  /// No description provided for @totalSalary.
  ///
  /// In en, this message translates to:
  /// **'Total Salary'**
  String get totalSalary;

  /// No description provided for @downloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get downloadPdf;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInformation;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateOfBirth;

  /// No description provided for @nationality.
  ///
  /// In en, this message translates to:
  /// **'Nationality'**
  String get nationality;

  /// No description provided for @personalTaxId.
  ///
  /// In en, this message translates to:
  /// **'Personal Tax ID'**
  String get personalTaxId;

  /// No description provided for @employeeInformation.
  ///
  /// In en, this message translates to:
  /// **'Employee Information'**
  String get employeeInformation;

  /// No description provided for @employeeType.
  ///
  /// In en, this message translates to:
  /// **'Employee Type'**
  String get employeeType;

  /// No description provided for @jobTitle.
  ///
  /// In en, this message translates to:
  /// **'Job Title'**
  String get jobTitle;

  /// No description provided for @employeeOfTheMonth.
  ///
  /// In en, this message translates to:
  /// **'Employee of The Month'**
  String get employeeOfTheMonth;

  /// No description provided for @employeeOfTheYear.
  ///
  /// In en, this message translates to:
  /// **'Employee of The Year'**
  String get employeeOfTheYear;

  /// No description provided for @employeeOfTheQuarter.
  ///
  /// In en, this message translates to:
  /// **'Employee of The Quarter'**
  String get employeeOfTheQuarter;

  /// No description provided for @subscriptionPlan.
  ///
  /// In en, this message translates to:
  /// **'Subscription Plan'**
  String get subscriptionPlan;

  /// No description provided for @surveySubmitted.
  ///
  /// In en, this message translates to:
  /// **'Survey Submitted'**
  String get surveySubmitted;

  /// No description provided for @thankYouForCompletingSurvey.
  ///
  /// In en, this message translates to:
  /// **'Thank you for completing the survey!'**
  String get thankYouForCompletingSurvey;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @rateOverallDesign.
  ///
  /// In en, this message translates to:
  /// **'How would you rate the overall look and feel of the new design'**
  String get rateOverallDesign;

  /// No description provided for @satisfiedWithPerformance.
  ///
  /// In en, this message translates to:
  /// **'How satisfied are you with the app performance'**
  String get satisfiedWithPerformance;

  /// No description provided for @easyToNavigate.
  ///
  /// In en, this message translates to:
  /// **'How easy is it to navigate the app'**
  String get easyToNavigate;

  /// No description provided for @recommendAppToOthers.
  ///
  /// In en, this message translates to:
  /// **'Would you recommend our app to others'**
  String get recommendAppToOthers;

  /// No description provided for @rateCustomerSupport.
  ///
  /// In en, this message translates to:
  /// **'How would you rate our customer support'**
  String get rateCustomerSupport;

  /// No description provided for @excellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get excellent;

  /// No description provided for @good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get good;

  /// No description provided for @average.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get average;

  /// No description provided for @poor.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get poor;

  /// No description provided for @verySatisfied.
  ///
  /// In en, this message translates to:
  /// **'Very Satisfied'**
  String get verySatisfied;

  /// No description provided for @satisfied.
  ///
  /// In en, this message translates to:
  /// **'Satisfied'**
  String get satisfied;

  /// No description provided for @neutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get neutral;

  /// No description provided for @unsatisfied.
  ///
  /// In en, this message translates to:
  /// **'Unsatisfied'**
  String get unsatisfied;

  /// No description provided for @veryEasy.
  ///
  /// In en, this message translates to:
  /// **'Very Easy'**
  String get veryEasy;

  /// No description provided for @easy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get easy;

  /// No description provided for @averageDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get averageDifficulty;

  /// No description provided for @difficult.
  ///
  /// In en, this message translates to:
  /// **'Difficult'**
  String get difficult;

  /// No description provided for @definitely.
  ///
  /// In en, this message translates to:
  /// **'Definitely'**
  String get definitely;

  /// No description provided for @maybe.
  ///
  /// In en, this message translates to:
  /// **'Maybe'**
  String get maybe;

  /// No description provided for @notSure.
  ///
  /// In en, this message translates to:
  /// **'Not Sure'**
  String get notSure;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @quickDesignFeedbackSurvey.
  ///
  /// In en, this message translates to:
  /// **'Quick Design Feedback Survey'**
  String get quickDesignFeedbackSurvey;

  /// No description provided for @honestFeedbackToImproveDesign.
  ///
  /// In en, this message translates to:
  /// **'We want your honest feedback to improve our designs.'**
  String get honestFeedbackToImproveDesign;

  /// No description provided for @startSurvey.
  ///
  /// In en, this message translates to:
  /// **'Start Survey'**
  String get startSurvey;

  /// No description provided for @tellUsWhatYouThinkAboutDesign.
  ///
  /// In en, this message translates to:
  /// **'Tell Us What You Think About Our Design'**
  String get tellUsWhatYouThinkAboutDesign;

  /// No description provided for @letUsKnowWhatWorksAndWhatDoesnt.
  ///
  /// In en, this message translates to:
  /// **'Let us know what works and what doesn’t.'**
  String get letUsKnowWhatWorksAndWhatDoesnt;

  /// No description provided for @teamProjectHrSoftware.
  ///
  /// In en, this message translates to:
  /// **'Team Project HR Software'**
  String get teamProjectHrSoftware;

  /// No description provided for @thisIsHrSaasProjectTeam.
  ///
  /// In en, this message translates to:
  /// **'This is HR SaaS project team.'**
  String get thisIsHrSaasProjectTeam;

  /// No description provided for @teamProjectCrmSoftware.
  ///
  /// In en, this message translates to:
  /// **'Team Project CRM Software'**
  String get teamProjectCrmSoftware;

  /// No description provided for @thisIsCrmSaasProjectTeam.
  ///
  /// In en, this message translates to:
  /// **'This is CRM SaaS project team.'**
  String get thisIsCrmSaasProjectTeam;

  /// No description provided for @teamDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Team Developer'**
  String get teamDeveloper;

  /// No description provided for @thisIsDeveloperTeam.
  ///
  /// In en, this message translates to:
  /// **'This is Developer team.'**
  String get thisIsDeveloperTeam;

  /// No description provided for @noTitle.
  ///
  /// In en, this message translates to:
  /// **'No title'**
  String get noTitle;

  /// No description provided for @userPage.
  ///
  /// In en, this message translates to:
  /// **'User Page'**
  String get userPage;

  /// No description provided for @noUserLoaded.
  ///
  /// In en, this message translates to:
  /// **'No User Loaded'**
  String get noUserLoaded;

  /// No description provided for @createDepartment.
  ///
  /// In en, this message translates to:
  /// **'Create Department'**
  String get createDepartment;

  /// No description provided for @departmentName.
  ///
  /// In en, this message translates to:
  /// **'Department Name'**
  String get departmentName;

  /// No description provided for @enterDepartmentName.
  ///
  /// In en, this message translates to:
  /// **'Enter Department Name'**
  String get enterDepartmentName;

  /// No description provided for @enterDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter Description'**
  String get enterDescription;

  /// No description provided for @pleaseEnterDescription.
  ///
  /// In en, this message translates to:
  /// **'Please enter description'**
  String get pleaseEnterDescription;

  /// No description provided for @shift.
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get shift;

  /// No description provided for @switchAgency.
  ///
  /// In en, this message translates to:
  /// **'Switch Agency'**
  String get switchAgency;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @noticePage.
  ///
  /// In en, this message translates to:
  /// **'Notice Page'**
  String get noticePage;

  /// No description provided for @teams.
  ///
  /// In en, this message translates to:
  /// **'Teams'**
  String get teams;

  /// No description provided for @filterOption.
  ///
  /// In en, this message translates to:
  /// **'Filter Option'**
  String get filterOption;

  /// No description provided for @leaveReport.
  ///
  /// In en, this message translates to:
  /// **'Leave Report'**
  String get leaveReport;

  /// No description provided for @leaveSettings.
  ///
  /// In en, this message translates to:
  /// **'Leave Settings'**
  String get leaveSettings;

  /// No description provided for @rewardHistory.
  ///
  /// In en, this message translates to:
  /// **'Reward History'**
  String get rewardHistory;

  /// No description provided for @caseConversion.
  ///
  /// In en, this message translates to:
  /// **'Case Conversion'**
  String get caseConversion;

  /// No description provided for @meeting.
  ///
  /// In en, this message translates to:
  /// **'Meeting'**
  String get meeting;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @employee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get employee;

  /// No description provided for @deleteAttendance.
  ///
  /// In en, this message translates to:
  /// **'Delete Attendance'**
  String get deleteAttendance;

  /// No description provided for @attendanceDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Attendance deleted successfully'**
  String get attendanceDeletedSuccessfully;

  /// No description provided for @failedToDeleteAttendance.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete attendance'**
  String get failedToDeleteAttendance;

  /// No description provided for @attendanceEntry.
  ///
  /// In en, this message translates to:
  /// **'Attendance Entry'**
  String get attendanceEntry;

  /// No description provided for @selectType.
  ///
  /// In en, this message translates to:
  /// **'Select Type'**
  String get selectType;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (Optional)'**
  String get noteOptional;

  /// No description provided for @typeYourNote.
  ///
  /// In en, this message translates to:
  /// **'Type your Note'**
  String get typeYourNote;

  /// No description provided for @pleaseSelectAllRequiredFields.
  ///
  /// In en, this message translates to:
  /// **'Please select all required fields'**
  String get pleaseSelectAllRequiredFields;

  /// No description provided for @attendanceCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Attendance created successfully!'**
  String get attendanceCreatedSuccessfully;

  /// No description provided for @failedToCreateAttendance.
  ///
  /// In en, this message translates to:
  /// **'Failed to create attendance'**
  String get failedToCreateAttendance;

  /// No description provided for @editAttendance.
  ///
  /// In en, this message translates to:
  /// **'Edit Attendance'**
  String get editAttendance;

  /// No description provided for @attendanceUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Attendance updated successfully!'**
  String get attendanceUpdatedSuccessfully;

  /// No description provided for @failedToUpdateAttendance.
  ///
  /// In en, this message translates to:
  /// **'Failed to update attendance'**
  String get failedToUpdateAttendance;

  /// No description provided for @branchDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Branch deleted successfully'**
  String get branchDeletedSuccessfully;

  /// No description provided for @failedToDeleteBranch.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete branch'**
  String get failedToDeleteBranch;

  /// No description provided for @branchCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Branch created successfully!'**
  String get branchCreatedSuccessfully;

  /// No description provided for @failedToCreateBranch.
  ///
  /// In en, this message translates to:
  /// **'Failed to create branch'**
  String get failedToCreateBranch;

  /// No description provided for @createBranch.
  ///
  /// In en, this message translates to:
  /// **'Create Branch'**
  String get createBranch;

  /// No description provided for @branchName.
  ///
  /// In en, this message translates to:
  /// **'Branch Name'**
  String get branchName;

  /// No description provided for @enterBranchName.
  ///
  /// In en, this message translates to:
  /// **'Enter Branch Name'**
  String get enterBranchName;

  /// No description provided for @pleaseEnterBranchName.
  ///
  /// In en, this message translates to:
  /// **'Please enter branch name'**
  String get pleaseEnterBranchName;

  /// No description provided for @branchUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Branch updated successfully!'**
  String get branchUpdatedSuccessfully;

  /// No description provided for @failedToUpdateBranch.
  ///
  /// In en, this message translates to:
  /// **'Failed to update branch'**
  String get failedToUpdateBranch;

  /// No description provided for @updateBranch.
  ///
  /// In en, this message translates to:
  /// **'Update Branch'**
  String get updateBranch;

  /// No description provided for @enterBranchTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Branch Title'**
  String get enterBranchTitle;

  /// No description provided for @pleaseEnterBranchTitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter branch title'**
  String get pleaseEnterBranchTitle;

  /// No description provided for @createHoliday.
  ///
  /// In en, this message translates to:
  /// **'Create Holiday'**
  String get createHoliday;

  /// No description provided for @deleteCaseCategory.
  ///
  /// In en, this message translates to:
  /// **'Delete Case Category'**
  String get deleteCaseCategory;

  /// No description provided for @caseCategoryUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Case category updated successfully'**
  String get caseCategoryUpdatedSuccessfully;

  /// No description provided for @deleteCase.
  ///
  /// In en, this message translates to:
  /// **'Delete Case'**
  String get deleteCase;

  /// No description provided for @departmentCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Department created successfully!'**
  String get departmentCreatedSuccessfully;

  /// No description provided for @failedToCreateDepartment.
  ///
  /// In en, this message translates to:
  /// **'Failed to create department'**
  String get failedToCreateDepartment;

  /// No description provided for @pleaseEnterDepartmentName.
  ///
  /// In en, this message translates to:
  /// **'Please enter department name'**
  String get pleaseEnterDepartmentName;

  /// No description provided for @deleteDepartment.
  ///
  /// In en, this message translates to:
  /// **'Delete Department'**
  String get deleteDepartment;

  /// No description provided for @departmentDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Department deleted successfully'**
  String get departmentDeletedSuccessfully;

  /// No description provided for @failedToDeleteDepartment.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete department'**
  String get failedToDeleteDepartment;

  /// No description provided for @departmentUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Department updated successfully!'**
  String get departmentUpdatedSuccessfully;

  /// No description provided for @failedToUpdateDepartment.
  ///
  /// In en, this message translates to:
  /// **'Failed to update department'**
  String get failedToUpdateDepartment;

  /// No description provided for @updateDepartment.
  ///
  /// In en, this message translates to:
  /// **'Update Department'**
  String get updateDepartment;

  /// No description provided for @enterDepartmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Department Title'**
  String get enterDepartmentTitle;

  /// No description provided for @pleaseEnterDepartmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter department title'**
  String get pleaseEnterDepartmentTitle;

  /// No description provided for @passwordMin8Chars.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get passwordMin8Chars;

  /// No description provided for @start_sm.
  ///
  /// In en, this message translates to:
  /// **'start'**
  String get start_sm;

  /// No description provided for @training.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get training;

  /// No description provided for @createLeave.
  ///
  /// In en, this message translates to:
  /// **'Create Leave'**
  String get createLeave;

  /// No description provided for @enterYourReason.
  ///
  /// In en, this message translates to:
  /// **'Enter your reason'**
  String get enterYourReason;

  /// No description provided for @leaveCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Leave created successfully!'**
  String get leaveCreatedSuccessfully;

  /// No description provided for @failedToCreateLeave.
  ///
  /// In en, this message translates to:
  /// **'Failed to create leave'**
  String get failedToCreateLeave;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @successfully.
  ///
  /// In en, this message translates to:
  /// **'successfully'**
  String get successfully;

  /// No description provided for @rejectLeave.
  ///
  /// In en, this message translates to:
  /// **'Reject Leave'**
  String get rejectLeave;

  /// No description provided for @acceptLeave.
  ///
  /// In en, this message translates to:
  /// **'Accept Leave'**
  String get acceptLeave;

  /// No description provided for @selectMeetingStatus.
  ///
  /// In en, this message translates to:
  /// **'Select Meeting Status'**
  String get selectMeetingStatus;

  /// No description provided for @selectMeetingType.
  ///
  /// In en, this message translates to:
  /// **'Select Meeting Type'**
  String get selectMeetingType;

  /// No description provided for @meetingLink.
  ///
  /// In en, this message translates to:
  /// **'Meeting Link'**
  String get meetingLink;

  /// No description provided for @meetingAgenda.
  ///
  /// In en, this message translates to:
  /// **'Meeting Agenda'**
  String get meetingAgenda;

  /// No description provided for @meetingLinkIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Meeting link is required'**
  String get meetingLinkIsRequired;

  /// No description provided for @meetingScheduleCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Meeting schedule created successfully!'**
  String get meetingScheduleCreatedSuccessfully;

  /// No description provided for @failedToCreateMeeting.
  ///
  /// In en, this message translates to:
  /// **'Failed to create meeting'**
  String get failedToCreateMeeting;

  /// No description provided for @deleteMeeting.
  ///
  /// In en, this message translates to:
  /// **'Delete Meeting'**
  String get deleteMeeting;

  /// No description provided for @meetingDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Meeting deleted successfully'**
  String get meetingDeletedSuccessfully;

  /// No description provided for @failedToDeleteMeeting.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete meeting'**
  String get failedToDeleteMeeting;

  /// No description provided for @updateMeeting.
  ///
  /// In en, this message translates to:
  /// **'Update Meeting'**
  String get updateMeeting;

  /// No description provided for @meetingUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Meeting updated successfully!'**
  String get meetingUpdatedSuccessfully;

  /// No description provided for @failedToUpdateMeeting.
  ///
  /// In en, this message translates to:
  /// **'Failed to update meeting'**
  String get failedToUpdateMeeting;

  /// No description provided for @noticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Notice Title'**
  String get noticeTitle;

  /// No description provided for @enterNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter notice title'**
  String get enterNoticeTitle;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @discipline.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get discipline;

  /// No description provided for @pleaseEnterRoleName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a role name'**
  String get pleaseEnterRoleName;

  /// No description provided for @roleCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Role created successfully'**
  String get roleCreatedSuccessfully;

  /// No description provided for @createRole.
  ///
  /// In en, this message translates to:
  /// **'Create Role'**
  String get createRole;

  /// No description provided for @userWithThisRole.
  ///
  /// In en, this message translates to:
  /// **'User with this role'**
  String get userWithThisRole;

  /// No description provided for @permission.
  ///
  /// In en, this message translates to:
  /// **'Permission'**
  String get permission;

  /// No description provided for @deleteRole.
  ///
  /// In en, this message translates to:
  /// **'Delete role'**
  String get deleteRole;

  /// No description provided for @roleDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Role deleted successfully'**
  String get roleDeletedSuccessfully;

  /// No description provided for @failedToDeleteRole.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete role'**
  String get failedToDeleteRole;

  /// No description provided for @updateRole.
  ///
  /// In en, this message translates to:
  /// **'Update Role'**
  String get updateRole;

  /// No description provided for @roleUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Role updated successfully'**
  String get roleUpdatedSuccessfully;

  /// No description provided for @shiftCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Shift created successfully!'**
  String get shiftCreatedSuccessfully;

  /// No description provided for @failedToCreateShift.
  ///
  /// In en, this message translates to:
  /// **'Failed to create shift'**
  String get failedToCreateShift;

  /// No description provided for @createShift.
  ///
  /// In en, this message translates to:
  /// **'Create Shift'**
  String get createShift;

  /// No description provided for @shiftName.
  ///
  /// In en, this message translates to:
  /// **'Shift Name'**
  String get shiftName;

  /// No description provided for @enterShiftName.
  ///
  /// In en, this message translates to:
  /// **'Enter Shift Name'**
  String get enterShiftName;

  /// No description provided for @pleaseEnterShiftName.
  ///
  /// In en, this message translates to:
  /// **'Please enter shift name'**
  String get pleaseEnterShiftName;

  /// No description provided for @shifts.
  ///
  /// In en, this message translates to:
  /// **'Shifts'**
  String get shifts;

  /// No description provided for @noShiftsFound.
  ///
  /// In en, this message translates to:
  /// **'No shifts found'**
  String get noShiftsFound;

  /// No description provided for @deleteShift.
  ///
  /// In en, this message translates to:
  /// **'Delete Shift'**
  String get deleteShift;

  /// No description provided for @shiftDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Shift deleted successfully'**
  String get shiftDeletedSuccessfully;

  /// No description provided for @failedToDeleteShift.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete shift'**
  String get failedToDeleteShift;

  /// No description provided for @shiftUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Shift updated successfully!'**
  String get shiftUpdatedSuccessfully;

  /// No description provided for @failedToUpdateShift.
  ///
  /// In en, this message translates to:
  /// **'Failed to update shift'**
  String get failedToUpdateShift;

  /// No description provided for @updateShift.
  ///
  /// In en, this message translates to:
  /// **'Update Shift'**
  String get updateShift;

  /// No description provided for @enterShiftTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Shift Title'**
  String get enterShiftTitle;

  /// No description provided for @pleaseEnterShiftTitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter shift title'**
  String get pleaseEnterShiftTitle;

  /// No description provided for @subscriptionCanceledSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Subscription Canceled Successfully'**
  String get subscriptionCanceledSuccessfully;

  /// No description provided for @failedToCancelSubscription.
  ///
  /// In en, this message translates to:
  /// **'Failed To Cancel Subscription'**
  String get failedToCancelSubscription;

  /// No description provided for @subscriptionAlreadyCanceled.
  ///
  /// In en, this message translates to:
  /// **'Subscription Is Already Canceled'**
  String get subscriptionAlreadyCanceled;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @cancelSubscription.
  ///
  /// In en, this message translates to:
  /// **'Cancel Subscription'**
  String get cancelSubscription;

  /// No description provided for @authenticationTokenNotFound.
  ///
  /// In en, this message translates to:
  /// **'Authentication token not found.'**
  String get authenticationTokenNotFound;

  /// No description provided for @notEligibleForPurchase.
  ///
  /// In en, this message translates to:
  /// **'Not eligible for purchase.'**
  String get notEligibleForPurchase;

  /// No description provided for @packageNotEligible.
  ///
  /// In en, this message translates to:
  /// **'Package not eligible.'**
  String get packageNotEligible;

  /// No description provided for @unexpectedError.
  ///
  /// In en, this message translates to:
  /// **'Unexpected error'**
  String get unexpectedError;

  /// No description provided for @pleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get pleaseTryAgain;

  /// No description provided for @errorCheckingEligibility.
  ///
  /// In en, this message translates to:
  /// **'Error checking eligibility'**
  String get errorCheckingEligibility;

  /// No description provided for @monthlyBilling.
  ///
  /// In en, this message translates to:
  /// **'Monthly billing'**
  String get monthlyBilling;

  /// No description provided for @annuallyBilling.
  ///
  /// In en, this message translates to:
  /// **'Annually billing'**
  String get annuallyBilling;

  /// No description provided for @buyNow.
  ///
  /// In en, this message translates to:
  /// **'Buy Now'**
  String get buyNow;

  /// No description provided for @manageSubscription.
  ///
  /// In en, this message translates to:
  /// **'Manage Subscription'**
  String get manageSubscription;

  /// No description provided for @timesheetSubmittedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Timesheet submitted successfully!'**
  String get timesheetSubmittedSuccessfully;

  /// No description provided for @deleteTimesheet.
  ///
  /// In en, this message translates to:
  /// **'Delete Timesheet'**
  String get deleteTimesheet;

  /// No description provided for @timesheetDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Timesheet deleted successfully'**
  String get timesheetDeletedSuccessfully;

  /// No description provided for @failedToDeleteTimesheet.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete timesheet'**
  String get failedToDeleteTimesheet;

  /// No description provided for @course.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get course;

  /// No description provided for @caseText.
  ///
  /// In en, this message translates to:
  /// **'Case'**
  String get caseText;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @assetCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Asset created successfully!'**
  String get assetCreatedSuccessfully;

  /// No description provided for @failedToCreateAsset.
  ///
  /// In en, this message translates to:
  /// **'Failed to create asset'**
  String get failedToCreateAsset;

  /// No description provided for @noAssetsFound.
  ///
  /// In en, this message translates to:
  /// **'No assets found'**
  String get noAssetsFound;

  /// No description provided for @assetDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Asset deleted successfully'**
  String get assetDeletedSuccessfully;

  /// No description provided for @failedToDeleteAsset.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete asset'**
  String get failedToDeleteAsset;

  /// No description provided for @updateAsset.
  ///
  /// In en, this message translates to:
  /// **'Update Asset'**
  String get updateAsset;

  /// No description provided for @assetUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Asset updated successfully'**
  String get assetUpdatedSuccessfully;

  /// No description provided for @failedToUpdateAsset.
  ///
  /// In en, this message translates to:
  /// **'Failed to update asset'**
  String get failedToUpdateAsset;

  /// No description provided for @noCourseDetailsFound.
  ///
  /// In en, this message translates to:
  /// **'No course details found'**
  String get noCourseDetailsFound;

  /// No description provided for @iframe.
  ///
  /// In en, this message translates to:
  /// **'Iframe'**
  String get iframe;

  /// No description provided for @imageView.
  ///
  /// In en, this message translates to:
  /// **'Image View'**
  String get imageView;

  /// No description provided for @textLesson.
  ///
  /// In en, this message translates to:
  /// **'Text Lesson'**
  String get textLesson;

  /// No description provided for @createSection.
  ///
  /// In en, this message translates to:
  /// **'Create Section'**
  String get createSection;

  /// No description provided for @updateSection.
  ///
  /// In en, this message translates to:
  /// **'Update Section'**
  String get updateSection;

  /// No description provided for @sectionCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Section created successfully'**
  String get sectionCreatedSuccessfully;

  /// No description provided for @failedToCreateSection.
  ///
  /// In en, this message translates to:
  /// **'Failed to create section'**
  String get failedToCreateSection;

  /// No description provided for @deleteBrance.
  ///
  /// In en, this message translates to:
  /// **'Delete Branch'**
  String get deleteBrance;

  /// No description provided for @deleteSection.
  ///
  /// In en, this message translates to:
  /// **'Delete Section'**
  String get deleteSection;

  /// No description provided for @sectionDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Section deleted successfully'**
  String get sectionDeletedSuccessfully;

  /// No description provided for @failedToDeleteSection.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete section'**
  String get failedToDeleteSection;

  /// No description provided for @sectionUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Section updated successfully'**
  String get sectionUpdatedSuccessfully;

  /// No description provided for @failedToUpdateSection.
  ///
  /// In en, this message translates to:
  /// **'Failed to update section'**
  String get failedToUpdateSection;

  /// No description provided for @deleteCourse.
  ///
  /// In en, this message translates to:
  /// **'Delete Course'**
  String get deleteCourse;

  /// No description provided for @courseDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Course deleted successfully'**
  String get courseDeletedSuccessfully;

  /// No description provided for @failedToDeleteCourse.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete course'**
  String get failedToDeleteCourse;

  /// No description provided for @createCourse.
  ///
  /// In en, this message translates to:
  /// **'Create Course'**
  String get createCourse;

  /// No description provided for @courseCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Course created successfully'**
  String get courseCreatedSuccessfully;

  /// No description provided for @failedToCreateCourse.
  ///
  /// In en, this message translates to:
  /// **'Failed to create course'**
  String get failedToCreateCourse;

  /// No description provided for @enterCourseTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter course title'**
  String get enterCourseTitle;

  /// No description provided for @pleaseEnterCourseTitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter course title'**
  String get pleaseEnterCourseTitle;

  /// No description provided for @updateCourse.
  ///
  /// In en, this message translates to:
  /// **'Update Course'**
  String get updateCourse;

  /// No description provided for @courseUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Course updated successfully'**
  String get courseUpdatedSuccessfully;

  /// No description provided for @failedToUpdateCourse.
  ///
  /// In en, this message translates to:
  /// **'Failed to update course'**
  String get failedToUpdateCourse;

  /// No description provided for @player.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get player;

  /// No description provided for @updatePermissions.
  ///
  /// In en, this message translates to:
  /// **'Update Permissions'**
  String get updatePermissions;

  /// No description provided for @permissionsUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Permissions updated successfully'**
  String get permissionsUpdatedSuccessfully;

  /// No description provided for @failedToUpdatePermissions.
  ///
  /// In en, this message translates to:
  /// **'Failed to update permissions'**
  String get failedToUpdatePermissions;

  /// No description provided for @noPermissionsFound.
  ///
  /// In en, this message translates to:
  /// **'No permissions found'**
  String get noPermissionsFound;

  /// No description provided for @refreshData.
  ///
  /// In en, this message translates to:
  /// **'Refresh Data'**
  String get refreshData;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @noTeamsFound.
  ///
  /// In en, this message translates to:
  /// **'No teams found'**
  String get noTeamsFound;

  /// No description provided for @totalAssets.
  ///
  /// In en, this message translates to:
  /// **'Total Assets'**
  String get totalAssets;

  /// No description provided for @employeeList.
  ///
  /// In en, this message translates to:
  /// **'Employee List'**
  String get employeeList;

  /// No description provided for @rolesPermissions.
  ///
  /// In en, this message translates to:
  /// **'Roles & Permissions'**
  String get rolesPermissions;

  /// No description provided for @task.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get task;

  /// No description provided for @tasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasks;

  /// No description provided for @noTasksFound.
  ///
  /// In en, this message translates to:
  /// **'No tasks found'**
  String get noTasksFound;

  /// No description provided for @taskType.
  ///
  /// In en, this message translates to:
  /// **'Task Type'**
  String get taskType;

  /// No description provided for @deleteTask.
  ///
  /// In en, this message translates to:
  /// **'Delete Task'**
  String get deleteTask;

  /// No description provided for @taskDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Task deleted successfully'**
  String get taskDeletedSuccessfully;

  /// No description provided for @failedToDeleteTask.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete task'**
  String get failedToDeleteTask;

  /// No description provided for @createTask.
  ///
  /// In en, this message translates to:
  /// **'Create Task'**
  String get createTask;

  /// No description provided for @pleaseEnterType.
  ///
  /// In en, this message translates to:
  /// **'Please enter type'**
  String get pleaseEnterType;

  /// No description provided for @selectProgress.
  ///
  /// In en, this message translates to:
  /// **'Select Progress'**
  String get selectProgress;

  /// No description provided for @editTask.
  ///
  /// In en, this message translates to:
  /// **'Edit Task'**
  String get editTask;

  /// No description provided for @updateTask.
  ///
  /// In en, this message translates to:
  /// **'Update Task'**
  String get updateTask;

  /// No description provided for @taskUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Task updated successfully'**
  String get taskUpdatedSuccessfully;

  /// No description provided for @failedToUpdateTask.
  ///
  /// In en, this message translates to:
  /// **'Failed to update task'**
  String get failedToUpdateTask;

  /// No description provided for @leaveTypes.
  ///
  /// In en, this message translates to:
  /// **'Leave Types'**
  String get leaveTypes;

  /// No description provided for @noLeaveTypesFound.
  ///
  /// In en, this message translates to:
  /// **'No leave types found'**
  String get noLeaveTypesFound;

  /// No description provided for @deleteLeaveType.
  ///
  /// In en, this message translates to:
  /// **'Delete Leave Type'**
  String get deleteLeaveType;

  /// No description provided for @leaveTypeDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Leave type deleted successfully'**
  String get leaveTypeDeletedSuccessfully;

  /// No description provided for @failedToDeleteLeaveType.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete leave type'**
  String get failedToDeleteLeaveType;

  /// No description provided for @createLeaveType.
  ///
  /// In en, this message translates to:
  /// **'Create Leave Type'**
  String get createLeaveType;

  /// No description provided for @leaveTypeCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Leave type created successfully'**
  String get leaveTypeCreatedSuccessfully;

  /// No description provided for @failedToCreateLeaveType.
  ///
  /// In en, this message translates to:
  /// **'Failed to create leave type'**
  String get failedToCreateLeaveType;

  /// No description provided for @updateLeaveType.
  ///
  /// In en, this message translates to:
  /// **'Update Leave Type'**
  String get updateLeaveType;

  /// No description provided for @leaveTypeUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Leave type updated successfully'**
  String get leaveTypeUpdatedSuccessfully;

  /// No description provided for @failedToUpdateLeaveType.
  ///
  /// In en, this message translates to:
  /// **'Failed to update leave type'**
  String get failedToUpdateLeaveType;

  /// No description provided for @enterLeaveTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter leave type title'**
  String get enterLeaveTypeTitle;

  /// No description provided for @pleaseEnterLeaveTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter leave type title'**
  String get pleaseEnterLeaveTypeTitle;

  /// No description provided for @leaveTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave Type Title'**
  String get leaveTypeTitle;

  /// No description provided for @payslipFields.
  ///
  /// In en, this message translates to:
  /// **'Payslip Fields'**
  String get payslipFields;

  /// No description provided for @noPayslipFieldsFound.
  ///
  /// In en, this message translates to:
  /// **'No payslip fields found'**
  String get noPayslipFieldsFound;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Field Name'**
  String get fieldName;

  /// No description provided for @fieldType.
  ///
  /// In en, this message translates to:
  /// **'Field Type'**
  String get fieldType;

  /// No description provided for @deletePayslipField.
  ///
  /// In en, this message translates to:
  /// **'Delete Payslip Field'**
  String get deletePayslipField;

  /// No description provided for @payslipFieldDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Payslip field deleted successfully'**
  String get payslipFieldDeletedSuccessfully;

  /// No description provided for @failedToDeletePayslipField.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete payslip field'**
  String get failedToDeletePayslipField;

  /// No description provided for @createPayslipField.
  ///
  /// In en, this message translates to:
  /// **'Create Payslip Field'**
  String get createPayslipField;

  /// No description provided for @payslipFieldCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Payslip field created successfully'**
  String get payslipFieldCreatedSuccessfully;

  /// No description provided for @failedToCreatePayslipField.
  ///
  /// In en, this message translates to:
  /// **'Failed to create payslip field'**
  String get failedToCreatePayslipField;

  /// No description provided for @payslipFieldName.
  ///
  /// In en, this message translates to:
  /// **'Payslip Field Name'**
  String get payslipFieldName;

  /// No description provided for @enterPayslipFieldName.
  ///
  /// In en, this message translates to:
  /// **'Enter payslip field name'**
  String get enterPayslipFieldName;

  /// No description provided for @pleaseEnterPayslipFieldName.
  ///
  /// In en, this message translates to:
  /// **'Please enter payslip field name'**
  String get pleaseEnterPayslipFieldName;

  /// No description provided for @updatePayslipField.
  ///
  /// In en, this message translates to:
  /// **'Update Payslip Field'**
  String get updatePayslipField;

  /// No description provided for @payslipFieldUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Payslip field updated successfully'**
  String get payslipFieldUpdatedSuccessfully;

  /// No description provided for @failedToUpdatePayslipField.
  ///
  /// In en, this message translates to:
  /// **'Failed to update payslip field'**
  String get failedToUpdatePayslipField;

  /// No description provided for @addUnit.
  ///
  /// In en, this message translates to:
  /// **'Add Unit'**
  String get addUnit;

  /// No description provided for @editUnit.
  ///
  /// In en, this message translates to:
  /// **'Edit Unit'**
  String get editUnit;

  /// No description provided for @unitName.
  ///
  /// In en, this message translates to:
  /// **'Unit Name'**
  String get unitName;

  /// No description provided for @enterUnitName.
  ///
  /// In en, this message translates to:
  /// **'Enter Unit Name'**
  String get enterUnitName;

  /// No description provided for @pleaseEnterUnitName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a unit name'**
  String get pleaseEnterUnitName;

  /// No description provided for @shortName.
  ///
  /// In en, this message translates to:
  /// **'Short Name'**
  String get shortName;

  /// No description provided for @enterShortName.
  ///
  /// In en, this message translates to:
  /// **'Enter Short Name'**
  String get enterShortName;

  /// No description provided for @pleaseEnterShortName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a short name'**
  String get pleaseEnterShortName;

  /// No description provided for @addBranch.
  ///
  /// In en, this message translates to:
  /// **'Add Branch'**
  String get addBranch;

  /// No description provided for @editBranch.
  ///
  /// In en, this message translates to:
  /// **'Edit Branch'**
  String get editBranch;

  /// No description provided for @branchCode.
  ///
  /// In en, this message translates to:
  /// **'Branch Code'**
  String get branchCode;

  /// No description provided for @enterBranchCode.
  ///
  /// In en, this message translates to:
  /// **'Enter Branch Code'**
  String get enterBranchCode;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @enterCity.
  ///
  /// In en, this message translates to:
  /// **'Enter City'**
  String get enterCity;

  /// No description provided for @area.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get area;

  /// No description provided for @enterArea.
  ///
  /// In en, this message translates to:
  /// **'Enter Area'**
  String get enterArea;

  /// No description provided for @isWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Is Warehouse'**
  String get isWarehouse;

  /// No description provided for @todaysSales.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Sales'**
  String get todaysSales;

  /// No description provided for @ordersToday.
  ///
  /// In en, this message translates to:
  /// **'Orders Today'**
  String get ordersToday;

  /// No description provided for @totalSales.
  ///
  /// In en, this message translates to:
  /// **'Total Sales'**
  String get totalSales;

  /// No description provided for @weeklySales.
  ///
  /// In en, this message translates to:
  /// **'Weekly Sales'**
  String get weeklySales;

  /// No description provided for @totalOrders.
  ///
  /// In en, this message translates to:
  /// **'Total Orders'**
  String get totalOrders;

  /// No description provided for @itemsSold.
  ///
  /// In en, this message translates to:
  /// **'Items Sold'**
  String get itemsSold;

  /// No description provided for @vsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'vs last mo.'**
  String get vsLastMonth;

  /// No description provided for @vsLastWeek.
  ///
  /// In en, this message translates to:
  /// **'vs last wk.'**
  String get vsLastWeek;

  /// No description provided for @monthlySales.
  ///
  /// In en, this message translates to:
  /// **'Monthly Sales'**
  String get monthlySales;

  /// No description provided for @topSellingProducts.
  ///
  /// In en, this message translates to:
  /// **'Top Selling Products'**
  String get topSellingProducts;

  /// No description provided for @lowStockAlerts.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Alerts'**
  String get lowStockAlerts;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @soldSuffix.
  ///
  /// In en, this message translates to:
  /// **'sold'**
  String get soldSuffix;

  /// No description provided for @stockLabel.
  ///
  /// In en, this message translates to:
  /// **'stock'**
  String get stockLabel;

  /// No description provided for @showingCachedData.
  ///
  /// In en, this message translates to:
  /// **'Showing cached data'**
  String get showingCachedData;

  /// No description provided for @failedToLoadDashboard.
  ///
  /// In en, this message translates to:
  /// **'Failed to load dashboard'**
  String get failedToLoadDashboard;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn': return AppLocalizationsBn();
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}

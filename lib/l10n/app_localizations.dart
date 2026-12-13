import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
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
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'APPROVED'**
  String get approved;

  /// No description provided for @copyrightAllRightsReserved.
  ///
  /// In en, this message translates to:
  /// **'October 6 University. All rights reserved.'**
  String get copyrightAllRightsReserved;

  /// No description provided for @assigned.
  ///
  /// In en, this message translates to:
  /// **'ASSIGNED'**
  String get assigned;

  /// No description provided for @aboutO6u.
  ///
  /// In en, this message translates to:
  /// **'About O6U'**
  String get aboutO6u;

  /// No description provided for @accountLockedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Account locked successfully'**
  String get accountLockedSuccessfully;

  /// No description provided for @accountUnlockedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Account unlocked successfully'**
  String get accountUnlockedSuccessfully;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addDepartment.
  ///
  /// In en, this message translates to:
  /// **'Add Department'**
  String get addDepartment;

  /// No description provided for @addFacultyStaff.
  ///
  /// In en, this message translates to:
  /// **'Add Faculty Staff'**
  String get addFacultyStaff;

  /// No description provided for @addNewDepartment.
  ///
  /// In en, this message translates to:
  /// **'Add New Department'**
  String get addNewDepartment;

  /// No description provided for @addNewMember.
  ///
  /// In en, this message translates to:
  /// **'Add New Member'**
  String get addNewMember;

  /// No description provided for @noFacultyStaffAdded.
  ///
  /// In en, this message translates to:
  /// **'No faculty staff added'**
  String get noFacultyStaffAdded;

  /// No description provided for @noDepartment.
  ///
  /// In en, this message translates to:
  /// **'No Department'**
  String get noDepartment;

  /// No description provided for @noDepartmentsAdded.
  ///
  /// In en, this message translates to:
  /// **'No departments added'**
  String get noDepartmentsAdded;

  /// No description provided for @chooseDepartment.
  ///
  /// In en, this message translates to:
  /// **'Choose Department'**
  String get chooseDepartment;

  /// No description provided for @editData.
  ///
  /// In en, this message translates to:
  /// **'Edit Data'**
  String get editData;

  /// No description provided for @editDepartment.
  ///
  /// In en, this message translates to:
  /// **'Edit Department'**
  String get editDepartment;

  /// No description provided for @addAdmin.
  ///
  /// In en, this message translates to:
  /// **'Add Admin'**
  String get addAdmin;

  /// No description provided for @addHall.
  ///
  /// In en, this message translates to:
  /// **'Add Hall'**
  String get addHall;

  /// No description provided for @addNewAdmin.
  ///
  /// In en, this message translates to:
  /// **'Add New Admin'**
  String get addNewAdmin;

  /// No description provided for @addNewHall.
  ///
  /// In en, this message translates to:
  /// **'Add New Hall'**
  String get addNewHall;

  /// No description provided for @addToSchedule.
  ///
  /// In en, this message translates to:
  /// **'Add To Schedule'**
  String get addToSchedule;

  /// No description provided for @addNewSchedule.
  ///
  /// In en, this message translates to:
  /// **'Add new schedule'**
  String get addNewSchedule;

  /// No description provided for @levelSchedules.
  ///
  /// In en, this message translates to:
  /// **'Level Schedules'**
  String get levelSchedules;

  /// No description provided for @staffSchedules.
  ///
  /// In en, this message translates to:
  /// **'Staff Schedules'**
  String get staffSchedules;

  /// No description provided for @facultyStructure.
  ///
  /// In en, this message translates to:
  /// **'Faculty Structure'**
  String get facultyStructure;

  /// No description provided for @facultyResources.
  ///
  /// In en, this message translates to:
  /// **'Faculty Resources'**
  String get facultyResources;

  /// No description provided for @manageLevelsSubjectsGroups.
  ///
  /// In en, this message translates to:
  /// **'Manage levels, subjects, and groups'**
  String get manageLevelsSubjectsGroups;

  /// No description provided for @manageDoctorsDepartments.
  ///
  /// In en, this message translates to:
  /// **'Manage faculty staff and departments'**
  String get manageDoctorsDepartments;

  /// No description provided for @levels.
  ///
  /// In en, this message translates to:
  /// **'Levels'**
  String get levels;

  /// No description provided for @subjects.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get subjects;

  /// No description provided for @groups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get groups;

  /// No description provided for @doctors.
  ///
  /// In en, this message translates to:
  /// **'Faculty Staff'**
  String get doctors;

  /// No description provided for @departments.
  ///
  /// In en, this message translates to:
  /// **'Departments'**
  String get departments;

  /// No description provided for @addLevel.
  ///
  /// In en, this message translates to:
  /// **'Add Level'**
  String get addLevel;

  /// No description provided for @editLevel.
  ///
  /// In en, this message translates to:
  /// **'Edit Level'**
  String get editLevel;

  /// No description provided for @deleteLevel.
  ///
  /// In en, this message translates to:
  /// **'Delete Level'**
  String get deleteLevel;

  /// No description provided for @levelName.
  ///
  /// In en, this message translates to:
  /// **'Level Name'**
  String get levelName;

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get level;

  /// No description provided for @subjectName.
  ///
  /// In en, this message translates to:
  /// **'Subject Name'**
  String get subjectName;

  /// No description provided for @groupName.
  ///
  /// In en, this message translates to:
  /// **'Group Name'**
  String get groupName;

  /// No description provided for @departmentName.
  ///
  /// In en, this message translates to:
  /// **'Department Name'**
  String get departmentName;

  /// No description provided for @department.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get department;

  /// No description provided for @facultyManagement.
  ///
  /// In en, this message translates to:
  /// **'Faculty Management'**
  String get facultyManagement;

  /// No description provided for @adding.
  ///
  /// In en, this message translates to:
  /// **'Adding...'**
  String get adding;

  /// No description provided for @admin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get admin;

  /// No description provided for @adminUser.
  ///
  /// In en, this message translates to:
  /// **'Admin User'**
  String get adminUser;

  /// No description provided for @adminAccountCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Admin account created successfully'**
  String get adminAccountCreatedSuccessfully;

  /// No description provided for @adminAccountCreatedSuccessfully1.
  ///
  /// In en, this message translates to:
  /// **'Admin account created successfully!'**
  String get adminAccountCreatedSuccessfully1;

  /// No description provided for @admins.
  ///
  /// In en, this message translates to:
  /// **'Admins'**
  String get admins;

  /// No description provided for @advancedFilters.
  ///
  /// In en, this message translates to:
  /// **'Advanced Filters'**
  String get advancedFilters;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @allCapacity.
  ///
  /// In en, this message translates to:
  /// **'All Capacity'**
  String get allCapacity;

  /// No description provided for @allDays.
  ///
  /// In en, this message translates to:
  /// **'All Days'**
  String get allDays;

  /// No description provided for @allFaculties.
  ///
  /// In en, this message translates to:
  /// **'All Faculties'**
  String get allFaculties;

  /// No description provided for @allHalls.
  ///
  /// In en, this message translates to:
  /// **'All Halls'**
  String get allHalls;

  /// No description provided for @allSlots.
  ///
  /// In en, this message translates to:
  /// **'All Slots'**
  String get allSlots;

  /// No description provided for @allState.
  ///
  /// In en, this message translates to:
  /// **'All State'**
  String get allState;

  /// No description provided for @allStatus.
  ///
  /// In en, this message translates to:
  /// **'All Status'**
  String get allStatus;

  /// No description provided for @allTimes.
  ///
  /// In en, this message translates to:
  /// **'All Times'**
  String get allTimes;

  /// No description provided for @allTypes.
  ///
  /// In en, this message translates to:
  /// **'All Types'**
  String get allTypes;

  /// No description provided for @allHallsAreCurrentlyOccupiedOrDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'All halls are currently occupied or do not match your request.\nTry adjusting your request or check again later.'**
  String get allHallsAreCurrentlyOccupiedOrDoNotMatch;

  /// No description provided for @anOverviewOfUniversityHallManagementSyst.
  ///
  /// In en, this message translates to:
  /// **'An Overview of University Hall Management System Statistics'**
  String get anOverviewOfUniversityHallManagementSyst;

  /// No description provided for @anErrorOccurred.
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get anErrorOccurred;

  /// No description provided for @anErrorOccurredWhileLoadingTheData.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while loading the data'**
  String get anErrorOccurredWhileLoadingTheData;

  /// No description provided for @appliedArts.
  ///
  /// In en, this message translates to:
  /// **'Applied Arts'**
  String get appliedArts;

  /// No description provided for @appliedHealth.
  ///
  /// In en, this message translates to:
  /// **'Applied Health'**
  String get appliedHealth;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get applyFilters;

  /// No description provided for @approvedRequests.
  ///
  /// In en, this message translates to:
  /// **'Approved Requests'**
  String get approvedRequests;

  /// No description provided for @areYouSureYouWantToDeleteThisAdmin.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this admin?'**
  String get areYouSureYouWantToDeleteThisAdmin;

  /// No description provided for @areYouSureYouWantToDeleteThisRequest.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this request? This action cannot be undone.'**
  String get areYouSureYouWantToDeleteThisRequest;

  /// No description provided for @assignNotify.
  ///
  /// In en, this message translates to:
  /// **'Assign & Notify'**
  String get assignNotify;

  /// No description provided for @assignHall.
  ///
  /// In en, this message translates to:
  /// **'Assign Hall'**
  String get assignHall;

  /// No description provided for @assignHallToRequest.
  ///
  /// In en, this message translates to:
  /// **'Assign Hall to Request'**
  String get assignHallToRequest;

  /// No description provided for @assignedHall.
  ///
  /// In en, this message translates to:
  /// **'Assigned Hall:'**
  String get assignedHall;

  /// No description provided for @atLeast6Characters.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get atLeast6Characters;

  /// No description provided for @atLeastOneDigit09.
  ///
  /// In en, this message translates to:
  /// **'At least one digit (0-9)'**
  String get atLeastOneDigit09;

  /// No description provided for @atLeastOneLowercaseLetterAz.
  ///
  /// In en, this message translates to:
  /// **'At least one lowercase letter (a-z)'**
  String get atLeastOneLowercaseLetterAz;

  /// No description provided for @atLeastOneUppercaseLetterAz.
  ///
  /// In en, this message translates to:
  /// **'At least one uppercase letter (A-Z)'**
  String get atLeastOneUppercaseLetterAz;

  /// No description provided for @availability.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get availability;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @available0.
  ///
  /// In en, this message translates to:
  /// **'Available (0%)'**
  String get available0;

  /// No description provided for @availableHalls.
  ///
  /// In en, this message translates to:
  /// **'Available Halls'**
  String get availableHalls;

  /// No description provided for @backToBuildings.
  ///
  /// In en, this message translates to:
  /// **'Back to Buildings'**
  String get backToBuildings;

  /// No description provided for @bookAHallByFillingCourseDetailsAndSelect.
  ///
  /// In en, this message translates to:
  /// **'Book a hall by filling course details and selecting hall, day, and time slot'**
  String get bookAHallByFillingCourseDetailsAndSelect;

  /// No description provided for @buildingFloor.
  ///
  /// In en, this message translates to:
  /// **'Building ?, Floor ?'**
  String get buildingFloor;

  /// No description provided for @buildingOccupancyRate.
  ///
  /// In en, this message translates to:
  /// **'Building Occupancy Rate'**
  String get buildingOccupancyRate;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @capacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity'**
  String get capacity;

  /// No description provided for @capacityRange.
  ///
  /// In en, this message translates to:
  /// **'Capacity Range'**
  String get capacityRange;

  /// No description provided for @capacity1.
  ///
  /// In en, this message translates to:
  /// **'Capacity:'**
  String get capacity1;

  /// No description provided for @chooseDay.
  ///
  /// In en, this message translates to:
  /// **'Choose Day'**
  String get chooseDay;

  /// No description provided for @chooseHallType.
  ///
  /// In en, this message translates to:
  /// **'Choose Hall Type'**
  String get chooseHallType;

  /// No description provided for @choosePurpose.
  ///
  /// In en, this message translates to:
  /// **'Choose Purpose'**
  String get choosePurpose;

  /// No description provided for @chooseTimeSlot.
  ///
  /// In en, this message translates to:
  /// **'Choose Time Slot'**
  String get chooseTimeSlot;

  /// No description provided for @chooseAHall.
  ///
  /// In en, this message translates to:
  /// **'Choose a hall'**
  String get chooseAHall;

  /// No description provided for @university6October.
  ///
  /// In en, this message translates to:
  /// **'6th of October University'**
  String get university6October;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'This feature is coming soon.'**
  String get comingSoon;

  /// No description provided for @courseInformation.
  ///
  /// In en, this message translates to:
  /// **'Course Information'**
  String get courseInformation;

  /// No description provided for @scheduleCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Schedule Created Successfully!'**
  String get scheduleCreatedSuccessfully;

  /// No description provided for @selectHall.
  ///
  /// In en, this message translates to:
  /// **'Select Hall'**
  String get selectHall;

  /// No description provided for @selectDay.
  ///
  /// In en, this message translates to:
  /// **'Select Day'**
  String get selectDay;

  /// No description provided for @selectTime.
  ///
  /// In en, this message translates to:
  /// **'Select Time'**
  String get selectTime;

  /// No description provided for @startSlot.
  ///
  /// In en, this message translates to:
  /// **'Start Slot'**
  String get startSlot;

  /// No description provided for @durationSlots.
  ///
  /// In en, this message translates to:
  /// **'Duration (Slots)'**
  String get durationSlots;

  /// No description provided for @selectGroup.
  ///
  /// In en, this message translates to:
  /// **'Select Group'**
  String get selectGroup;

  /// No description provided for @selectType.
  ///
  /// In en, this message translates to:
  /// **'Select type'**
  String get selectType;

  /// No description provided for @lecture.
  ///
  /// In en, this message translates to:
  /// **'Lecture'**
  String get lecture;

  /// No description provided for @section.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get section;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @hallNumber.
  ///
  /// In en, this message translates to:
  /// **'Hall {number}'**
  String hallNumber(Object number);

  /// No description provided for @hallNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Hall Number'**
  String get hallNumberLabel;

  /// No description provided for @saturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get saturday;

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get friday;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get exportPdf;

  /// No description provided for @searchFacultyMember.
  ///
  /// In en, this message translates to:
  /// **'Search faculty member...'**
  String get searchFacultyMember;

  /// No description provided for @failedToLoadSchedules.
  ///
  /// In en, this message translates to:
  /// **'Failed to load schedules'**
  String get failedToLoadSchedules;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAll;

  /// No description provided for @clickOnABuildingToViewDetailedHallOccupa.
  ///
  /// In en, this message translates to:
  /// **'Click on a building to view detailed hall occupancy by time'**
  String get clickOnABuildingToViewDetailedHallOccupa;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @collegeSchedules.
  ///
  /// In en, this message translates to:
  /// **'College Schedules'**
  String get collegeSchedules;

  /// No description provided for @conference.
  ///
  /// In en, this message translates to:
  /// **'Conference'**
  String get conference;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @courseName.
  ///
  /// In en, this message translates to:
  /// **'Course Name'**
  String get courseName;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @createNewFacultyAdmin.
  ///
  /// In en, this message translates to:
  /// **'Create New Faculty Admin'**
  String get createNewFacultyAdmin;

  /// No description provided for @createNewReservation.
  ///
  /// In en, this message translates to:
  /// **'Create New Reservation'**
  String get createNewReservation;

  /// No description provided for @createReservation.
  ///
  /// In en, this message translates to:
  /// **'Create Reservation'**
  String get createReservation;

  /// No description provided for @createSchedule.
  ///
  /// In en, this message translates to:
  /// **'Create Schedule'**
  String get createSchedule;

  /// No description provided for @createAndManageFacultyAdministratorAccou.
  ///
  /// In en, this message translates to:
  /// **'Create and manage faculty administrator accounts'**
  String get createAndManageFacultyAdministratorAccou;

  /// No description provided for @createNewSchedulesForFacultyHallsAndClas.
  ///
  /// In en, this message translates to:
  /// **'Create new schedules for faculty halls and classes'**
  String get createNewSchedulesForFacultyHallsAndClas;

  /// No description provided for @createYourFirstHallBookingRequest.
  ///
  /// In en, this message translates to:
  /// **'Create your first hall booking request'**
  String get createYourFirstHallBookingRequest;

  /// No description provided for @createYourFirstReservationToSeeItHere.
  ///
  /// In en, this message translates to:
  /// **'Create your first reservation to see it here'**
  String get createYourFirstReservationToSeeItHere;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @deleteAdmin.
  ///
  /// In en, this message translates to:
  /// **'Delete Admin'**
  String get deleteAdmin;

  /// No description provided for @deleteFacultyAdmin.
  ///
  /// In en, this message translates to:
  /// **'Delete Faculty Admin'**
  String get deleteFacultyAdmin;

  /// No description provided for @deleteHall.
  ///
  /// In en, this message translates to:
  /// **'Delete Hall'**
  String get deleteHall;

  /// No description provided for @deleteRequest.
  ///
  /// In en, this message translates to:
  /// **'Delete Request'**
  String get deleteRequest;

  /// No description provided for @dentistry.
  ///
  /// In en, this message translates to:
  /// **'Dentistry'**
  String get dentistry;

  /// No description provided for @doYouWantToExitTheApplication.
  ///
  /// In en, this message translates to:
  /// **'Do you want to exit the application?'**
  String get doYouWantToExitTheApplication;

  /// No description provided for @doctorName.
  ///
  /// In en, this message translates to:
  /// **'Doctor Name'**
  String get doctorName;

  /// No description provided for @economics.
  ///
  /// In en, this message translates to:
  /// **'Economics'**
  String get economics;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editAdmin.
  ///
  /// In en, this message translates to:
  /// **'Edit Admin'**
  String get editAdmin;

  /// No description provided for @editHall.
  ///
  /// In en, this message translates to:
  /// **'Edit Hall'**
  String get editHall;

  /// No description provided for @editRequest.
  ///
  /// In en, this message translates to:
  /// **'Edit Request'**
  String get editRequest;

  /// No description provided for @education.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get education;

  /// No description provided for @emailIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get emailIsRequired;

  /// No description provided for @empty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get empty;

  /// No description provided for @engineering.
  ///
  /// In en, this message translates to:
  /// **'Engineering'**
  String get engineering;

  /// No description provided for @enterAValidArabicName.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Arabic name'**
  String get enterAValidArabicName;

  /// No description provided for @enterAValidEgyptianPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Egyptian phone number'**
  String get enterAValidEgyptianPhoneNumber;

  /// No description provided for @enterAValidEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get enterAValidEmailAddress;

  /// No description provided for @enterAValidNameLettersOnlyAtLeast3Charac.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid name (letters only, at least 3 characters)'**
  String get enterAValidNameLettersOnlyAtLeast3Charac;

  /// No description provided for @enterAValidPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get enterAValidPhoneNumber;

  /// No description provided for @enterCapacity.
  ///
  /// In en, this message translates to:
  /// **'Enter capacity'**
  String get enterCapacity;

  /// No description provided for @enterCourseName.
  ///
  /// In en, this message translates to:
  /// **'Enter course name'**
  String get enterCourseName;

  /// No description provided for @enterDoctorName.
  ///
  /// In en, this message translates to:
  /// **'Enter doctor name'**
  String get enterDoctorName;

  /// No description provided for @enterHallCapacityNumberOfPeople.
  ///
  /// In en, this message translates to:
  /// **'Enter hall capacity (number of people)'**
  String get enterHallCapacityNumberOfPeople;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter name'**
  String get enterName;

  /// No description provided for @enterNewPasswordLeaveEmptyToKeepCurrent.
  ///
  /// In en, this message translates to:
  /// **'Enter new password (leave empty to keep current)'**
  String get enterNewPasswordLeaveEmptyToKeepCurrent;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get enterPassword;

  /// No description provided for @enterPurpose.
  ///
  /// In en, this message translates to:
  /// **'Enter purpose'**
  String get enterPurpose;

  /// No description provided for @enterRejectionReason.
  ///
  /// In en, this message translates to:
  /// **'Enter rejection reason...'**
  String get enterRejectionReason;

  /// No description provided for @enterSubjectName.
  ///
  /// In en, this message translates to:
  /// **'Enter subject name'**
  String get enterSubjectName;

  /// No description provided for @enterUserName.
  ///
  /// In en, this message translates to:
  /// **'Enter user name'**
  String get enterUserName;

  /// No description provided for @enterYourUserName.
  ///
  /// In en, this message translates to:
  /// **'Enter your User Name'**
  String get enterYourUserName;

  /// No description provided for @enterYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterYourPassword;

  /// No description provided for @errorLoadingAdmins.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Admins'**
  String get errorLoadingAdmins;

  /// No description provided for @errorLoadingHalls.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Halls'**
  String get errorLoadingHalls;

  /// No description provided for @errorLoadingBuildingData.
  ///
  /// In en, this message translates to:
  /// **'Error loading building data'**
  String get errorLoadingBuildingData;

  /// No description provided for @errorLoadingDashboard.
  ///
  /// In en, this message translates to:
  /// **'Error loading dashboard'**
  String get errorLoadingDashboard;

  /// No description provided for @exit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @exitApp.
  ///
  /// In en, this message translates to:
  /// **'Exit App'**
  String get exitApp;

  /// No description provided for @exploreAllFacultiesAndTheirLectureHalls.
  ///
  /// In en, this message translates to:
  /// **'Explore all faculties and their lecture halls'**
  String get exploreAllFacultiesAndTheirLectureHalls;

  /// No description provided for @exploreAllHalls.
  ///
  /// In en, this message translates to:
  /// **'Explore all halls'**
  String get exploreAllHalls;

  /// No description provided for @faculties.
  ///
  /// In en, this message translates to:
  /// **'FACULTIES'**
  String get faculties;

  /// No description provided for @facultiesWillAppearHereOnceAdded.
  ///
  /// In en, this message translates to:
  /// **'Faculties will appear here once added'**
  String get facultiesWillAppearHereOnceAdded;

  /// No description provided for @faculty.
  ///
  /// In en, this message translates to:
  /// **'Faculty'**
  String get faculty;

  /// No description provided for @facultyAdminAccount.
  ///
  /// In en, this message translates to:
  /// **'Faculty Admin Account'**
  String get facultyAdminAccount;

  /// No description provided for @facultyAdminAccounts.
  ///
  /// In en, this message translates to:
  /// **'Faculty Admin Accounts'**
  String get facultyAdminAccounts;

  /// No description provided for @facultyAdministrator.
  ///
  /// In en, this message translates to:
  /// **'Faculty Administrator'**
  String get facultyAdministrator;

  /// No description provided for @facultyAdmins.
  ///
  /// In en, this message translates to:
  /// **'Faculty Admins'**
  String get facultyAdmins;

  /// No description provided for @facultyHallManagementSystem.
  ///
  /// In en, this message translates to:
  /// **'Faculty Hall Management System'**
  String get facultyHallManagementSystem;

  /// No description provided for @facultyIdIsMissing.
  ///
  /// In en, this message translates to:
  /// **'Faculty ID is missing'**
  String get facultyIdIsMissing;

  /// No description provided for @facultyOfAppliedArts.
  ///
  /// In en, this message translates to:
  /// **'Faculty of Applied Arts'**
  String get facultyOfAppliedArts;

  /// No description provided for @facultyOfAppliedHealthSciencesTechnology.
  ///
  /// In en, this message translates to:
  /// **'Faculty of Applied Health Sciences Technology'**
  String get facultyOfAppliedHealthSciencesTechnology;

  /// No description provided for @facultyOfDentistry.
  ///
  /// In en, this message translates to:
  /// **'Faculty of Dentistry'**
  String get facultyOfDentistry;

  /// No description provided for @facultyOfEconomics.
  ///
  /// In en, this message translates to:
  /// **'Faculty of Economics'**
  String get facultyOfEconomics;

  /// No description provided for @facultyOfEducation.
  ///
  /// In en, this message translates to:
  /// **'Faculty of Education'**
  String get facultyOfEducation;

  /// No description provided for @facultyOfEngineering.
  ///
  /// In en, this message translates to:
  /// **'Faculty of Engineering'**
  String get facultyOfEngineering;

  /// No description provided for @facultyOfInformationSystemsAndComputerSc.
  ///
  /// In en, this message translates to:
  /// **'Faculty of Information Systems and Computer Science'**
  String get facultyOfInformationSystemsAndComputerSc;

  /// No description provided for @facultyOfLanguagesAndTranslation.
  ///
  /// In en, this message translates to:
  /// **'Faculty of Languages and Translation'**
  String get facultyOfLanguagesAndTranslation;

  /// No description provided for @facultyOfMediaAndCommunicationArts.
  ///
  /// In en, this message translates to:
  /// **'Faculty of Media and Communication Arts'**
  String get facultyOfMediaAndCommunicationArts;

  /// No description provided for @facultyOfMedicineAndSurgery.
  ///
  /// In en, this message translates to:
  /// **'Faculty of Medicine and Surgery'**
  String get facultyOfMedicineAndSurgery;

  /// No description provided for @facultyOfNursing.
  ///
  /// In en, this message translates to:
  /// **'Faculty of Nursing'**
  String get facultyOfNursing;

  /// No description provided for @facultyOfPharmacy.
  ///
  /// In en, this message translates to:
  /// **'Faculty of Pharmacy'**
  String get facultyOfPharmacy;

  /// No description provided for @facultyOfPhysicalTherapy.
  ///
  /// In en, this message translates to:
  /// **'Faculty of Physical Therapy'**
  String get facultyOfPhysicalTherapy;

  /// No description provided for @facultyOfTourismAndHotels.
  ///
  /// In en, this message translates to:
  /// **'Faculty of Tourism and Hotels'**
  String get facultyOfTourismAndHotels;

  /// No description provided for @failedToSubmitRequest.
  ///
  /// In en, this message translates to:
  /// **'Failed to Submit Request'**
  String get failedToSubmitRequest;

  /// No description provided for @failedToCreateReservation.
  ///
  /// In en, this message translates to:
  /// **'Failed to create reservation'**
  String get failedToCreateReservation;

  /// No description provided for @failedToDeleteHall.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete hall'**
  String get failedToDeleteHall;

  /// No description provided for @failedToDeleteRequest.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete request'**
  String get failedToDeleteRequest;

  /// No description provided for @failedToLoadData.
  ///
  /// In en, this message translates to:
  /// **'Failed to load data'**
  String get failedToLoadData;

  /// No description provided for @failedToLoadDataForEditing.
  ///
  /// In en, this message translates to:
  /// **'Failed to load data for editing'**
  String get failedToLoadDataForEditing;

  /// No description provided for @failedToLoadDays.
  ///
  /// In en, this message translates to:
  /// **'Failed to load days'**
  String get failedToLoadDays;

  /// No description provided for @failedToLoadHallSchedule.
  ///
  /// In en, this message translates to:
  /// **'Failed to load hall schedule'**
  String get failedToLoadHallSchedule;

  /// No description provided for @failedToLoadHallTypes.
  ///
  /// In en, this message translates to:
  /// **'Failed to load hall types'**
  String get failedToLoadHallTypes;

  /// No description provided for @failedToLoadRequests.
  ///
  /// In en, this message translates to:
  /// **'Failed to load requests'**
  String get failedToLoadRequests;

  /// No description provided for @failedToLoadReservations.
  ///
  /// In en, this message translates to:
  /// **'Failed to load reservations'**
  String get failedToLoadReservations;

  /// No description provided for @failedToLoadTimeSlots.
  ///
  /// In en, this message translates to:
  /// **'Failed to load time slots'**
  String get failedToLoadTimeSlots;

  /// No description provided for @failedToUpdateRequest.
  ///
  /// In en, this message translates to:
  /// **'Failed to update request'**
  String get failedToUpdateRequest;

  /// No description provided for @fillInTheDetailsBelow.
  ///
  /// In en, this message translates to:
  /// **'Fill in the details below'**
  String get fillInTheDetailsBelow;

  /// No description provided for @fillInTheDetailsBelowToRequestAHallFromA.
  ///
  /// In en, this message translates to:
  /// **'Fill in the details below to request a hall from administration'**
  String get fillInTheDetailsBelowToRequestAHallFromA;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @finalText.
  ///
  /// In en, this message translates to:
  /// **'Final'**
  String get finalText;

  /// No description provided for @hallOwnership.
  ///
  /// In en, this message translates to:
  /// **'Hall Ownership'**
  String get hallOwnership;

  /// No description provided for @hallType.
  ///
  /// In en, this message translates to:
  /// **'Hall Type'**
  String get hallType;

  /// No description provided for @hallUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Hall Updated Successfully'**
  String get hallUpdatedSuccessfully;

  /// No description provided for @hallAddedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Hall Added Successfully'**
  String get hallAddedSuccessfully;

  /// No description provided for @hall.
  ///
  /// In en, this message translates to:
  /// **'Hall'**
  String get hall;

  /// No description provided for @hallAssignedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Hall Assigned Successfully'**
  String get hallAssignedSuccessfully;

  /// No description provided for @hallDeleted.
  ///
  /// In en, this message translates to:
  /// **'Hall deleted'**
  String get hallDeleted;

  /// No description provided for @hallDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Hall deleted successfully'**
  String get hallDeletedSuccessfully;

  /// No description provided for @halls.
  ///
  /// In en, this message translates to:
  /// **'Halls'**
  String get halls;

  /// No description provided for @hideFilters.
  ///
  /// In en, this message translates to:
  /// **'Hide Filters'**
  String get hideFilters;

  /// No description provided for @high80100.
  ///
  /// In en, this message translates to:
  /// **'High (80-100%)'**
  String get high80100;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @informationTechnology.
  ///
  /// In en, this message translates to:
  /// **'Information Technology'**
  String get informationTechnology;

  /// No description provided for @instructorName.
  ///
  /// In en, this message translates to:
  /// **'Instructor Name'**
  String get instructorName;

  /// No description provided for @invalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid'**
  String get invalid;

  /// No description provided for @invalidUsernameOrPassword.
  ///
  /// In en, this message translates to:
  /// **'Invalid UserName or Password'**
  String get invalidUsernameOrPassword;

  /// No description provided for @lab.
  ///
  /// In en, this message translates to:
  /// **'Lab'**
  String get lab;

  /// No description provided for @languagesTranslation.
  ///
  /// In en, this message translates to:
  /// **'Languages & Translation'**
  String get languagesTranslation;

  /// No description provided for @large.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get large;

  /// No description provided for @loadingFaculties.
  ///
  /// In en, this message translates to:
  /// **'Loading Faculties...'**
  String get loadingFaculties;

  /// No description provided for @loadingAdmins.
  ///
  /// In en, this message translates to:
  /// **'Loading admins...'**
  String get loadingAdmins;

  /// No description provided for @loadingDays.
  ///
  /// In en, this message translates to:
  /// **'Loading days...'**
  String get loadingDays;

  /// No description provided for @loadingRequests.
  ///
  /// In en, this message translates to:
  /// **'Loading requests...'**
  String get loadingRequests;

  /// No description provided for @loadingSchedule.
  ///
  /// In en, this message translates to:
  /// **'Loading schedule...'**
  String get loadingSchedule;

  /// No description provided for @loadingTimeSlots.
  ///
  /// In en, this message translates to:
  /// **'Loading time slots...'**
  String get loadingTimeSlots;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @locationName.
  ///
  /// In en, this message translates to:
  /// **'Location name'**
  String get locationName;

  /// No description provided for @lock.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get lock;

  /// No description provided for @lockAccount.
  ///
  /// In en, this message translates to:
  /// **'Lock Account'**
  String get lockAccount;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get locked;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @loginToContinue.
  ///
  /// In en, this message translates to:
  /// **'Login to continue'**
  String get loginToContinue;

  /// No description provided for @low149.
  ///
  /// In en, this message translates to:
  /// **'Low (1-49%)'**
  String get low149;

  /// No description provided for @mainLinks.
  ///
  /// In en, this message translates to:
  /// **'MAIN LINKS'**
  String get mainLinks;

  /// No description provided for @manageAndViewAllFacultyHallsAndTheirAvai.
  ///
  /// In en, this message translates to:
  /// **'Manage and view all faculty halls and their availability'**
  String get manageAndViewAllFacultyHallsAndTheirAvai;

  /// No description provided for @manageFacultyAdminAccounts.
  ///
  /// In en, this message translates to:
  /// **'Manage faculty admin accounts'**
  String get manageFacultyAdminAccounts;

  /// No description provided for @manageHallBookingRequests.
  ///
  /// In en, this message translates to:
  /// **'Manage hall booking requests'**
  String get manageHallBookingRequests;

  /// No description provided for @manageUniversityHalls.
  ///
  /// In en, this message translates to:
  /// **'Manage university halls'**
  String get manageUniversityHalls;

  /// No description provided for @max.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get max;

  /// No description provided for @mediaMass.
  ///
  /// In en, this message translates to:
  /// **'Media & Mass'**
  String get mediaMass;

  /// No description provided for @medicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get medicine;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @medium5079.
  ///
  /// In en, this message translates to:
  /// **'Medium (50-79%)'**
  String get medium5079;

  /// No description provided for @midterm.
  ///
  /// In en, this message translates to:
  /// **'Midterm'**
  String get midterm;

  /// No description provided for @min.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get min;

  /// No description provided for @myRequests.
  ///
  /// In en, this message translates to:
  /// **'My Requests'**
  String get myRequests;

  /// No description provided for @name1.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name1;

  /// No description provided for @nameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameIsRequired;

  /// No description provided for @newHallRequest.
  ///
  /// In en, this message translates to:
  /// **'New Hall Request'**
  String get newHallRequest;

  /// No description provided for @noAssignedRequests.
  ///
  /// In en, this message translates to:
  /// **'No Assigned Requests'**
  String get noAssignedRequests;

  /// No description provided for @noBuilding.
  ///
  /// In en, this message translates to:
  /// **'No Building'**
  String get noBuilding;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No Data'**
  String get noData;

  /// No description provided for @noFacultiesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No Faculties Available'**
  String get noFacultiesAvailable;

  /// No description provided for @noLevelsAddedYet.
  ///
  /// In en, this message translates to:
  /// **'No Levels Added Yet'**
  String get noLevelsAddedYet;

  /// No description provided for @startByAddingFirstLevel.
  ///
  /// In en, this message translates to:
  /// **'Start by adding the first level for your faculty now'**
  String get startByAddingFirstLevel;

  /// No description provided for @noHalls.
  ///
  /// In en, this message translates to:
  /// **'No Halls'**
  String get noHalls;

  /// No description provided for @noHallsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No Halls Available'**
  String get noHallsAvailable;

  /// No description provided for @noHallsFound.
  ///
  /// In en, this message translates to:
  /// **'No Halls Found'**
  String get noHallsFound;

  /// No description provided for @noHallsFoundWithDot.
  ///
  /// In en, this message translates to:
  /// **'No halls found.'**
  String get noHallsFoundWithDot;

  /// No description provided for @hallsFoundCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {type} Halls Found'**
  String hallsFoundCount(Object count, Object type);

  /// No description provided for @noName.
  ///
  /// In en, this message translates to:
  /// **'No Name'**
  String get noName;

  /// No description provided for @noPendingRequests.
  ///
  /// In en, this message translates to:
  /// **'No Pending Requests'**
  String get noPendingRequests;

  /// No description provided for @noRejectedRequests.
  ///
  /// In en, this message translates to:
  /// **'No Rejected Requests'**
  String get noRejectedRequests;

  /// No description provided for @noRequestsYet.
  ///
  /// In en, this message translates to:
  /// **'No Requests Yet'**
  String get noRequestsYet;

  /// No description provided for @noReservationsYet.
  ///
  /// In en, this message translates to:
  /// **'No Reservations Yet'**
  String get noReservationsYet;

  /// No description provided for @noResultFound.
  ///
  /// In en, this message translates to:
  /// **'No Result Found'**
  String get noResultFound;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No Results Found'**
  String get noResultsFound;

  /// No description provided for @noSuitableHallsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No Suitable Halls Available'**
  String get noSuitableHallsAvailable;

  /// No description provided for @noBuildingDataAvailableForThisDay.
  ///
  /// In en, this message translates to:
  /// **'No building data available for this day'**
  String get noBuildingDataAvailableForThisDay;

  /// No description provided for @noChangesDetected.
  ///
  /// In en, this message translates to:
  /// **'No changes detected'**
  String get noChangesDetected;

  /// No description provided for @noDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noDataAvailable;

  /// No description provided for @noDaysAvailable.
  ///
  /// In en, this message translates to:
  /// **'No days available'**
  String get noDaysAvailable;

  /// No description provided for @noHallDataAvailableForThisBuilding.
  ///
  /// In en, this message translates to:
  /// **'No hall data available for this building'**
  String get noHallDataAvailableForThisBuilding;

  /// No description provided for @noHallsAvailableInThisFaculty.
  ///
  /// In en, this message translates to:
  /// **'No halls available in this faculty'**
  String get noHallsAvailableInThisFaculty;

  /// No description provided for @noResultsFoundForYourSearch.
  ///
  /// In en, this message translates to:
  /// **'No results found for your search.'**
  String get noResultsFoundForYourSearch;

  /// No description provided for @noTimeSlotsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No time slots available'**
  String get noTimeSlotsAvailable;

  /// No description provided for @noValidChangesToSave.
  ///
  /// In en, this message translates to:
  /// **'No valid changes to save'**
  String get noValidChangesToSave;

  /// No description provided for @nursing.
  ///
  /// In en, this message translates to:
  /// **'Nursing'**
  String get nursing;

  /// No description provided for @october6University.
  ///
  /// In en, this message translates to:
  /// **'OCTOBER 6 UNIVERSITY'**
  String get october6University;

  /// No description provided for @occupancyLegend.
  ///
  /// In en, this message translates to:
  /// **'Occupancy Legend:'**
  String get occupancyLegend;

  /// No description provided for @occupied.
  ///
  /// In en, this message translates to:
  /// **'Occupied'**
  String get occupied;

  /// No description provided for @onlyNumbersAreAllowed.
  ///
  /// In en, this message translates to:
  /// **'Only numbers are allowed'**
  String get onlyNumbersAreAllowed;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'PENDING'**
  String get pending;

  /// No description provided for @pendingReview.
  ///
  /// In en, this message translates to:
  /// **'PENDING REVIEW'**
  String get pendingReview;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordRequirements.
  ///
  /// In en, this message translates to:
  /// **'Password Requirements'**
  String get passwordRequirements;

  /// No description provided for @passwordDoesNotMeetAllRequirements.
  ///
  /// In en, this message translates to:
  /// **'Password does not meet all requirements'**
  String get passwordDoesNotMeetAllRequirements;

  /// No description provided for @passwordDoesNotMeetRequirements.
  ///
  /// In en, this message translates to:
  /// **'Password does not meet requirements'**
  String get passwordDoesNotMeetRequirements;

  /// No description provided for @passwordIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordIsRequired;

  /// No description provided for @passwordMustBeAtLeast6Characters.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMustBeAtLeast6Characters;

  /// No description provided for @passwordMustNotExceed50Characters.
  ///
  /// In en, this message translates to:
  /// **'Password must not exceed 50 characters'**
  String get passwordMustNotExceed50Characters;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @pendingRequests.
  ///
  /// In en, this message translates to:
  /// **'Pending Requests'**
  String get pendingRequests;

  /// No description provided for @pharmacy.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy'**
  String get pharmacy;

  /// No description provided for @phoneNumberIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get phoneNumberIsRequired;

  /// No description provided for @physicalTherapy.
  ///
  /// In en, this message translates to:
  /// **'Physical Therapy'**
  String get physicalTherapy;

  /// No description provided for @pleaseConfirmYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get pleaseConfirmYourPassword;

  /// No description provided for @pleaseEnterARejectionReason.
  ///
  /// In en, this message translates to:
  /// **'Please enter a rejection reason'**
  String get pleaseEnterARejectionReason;

  /// No description provided for @pleaseEnterAValidCapacity.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid capacity'**
  String get pleaseEnterAValidCapacity;

  /// No description provided for @pleaseEnterCapacity.
  ///
  /// In en, this message translates to:
  /// **'Please enter capacity'**
  String get pleaseEnterCapacity;

  /// No description provided for @pleaseEnterDoctorName.
  ///
  /// In en, this message translates to:
  /// **'Please enter doctor name'**
  String get pleaseEnterDoctorName;

  /// No description provided for @pleaseEnterSubjectName.
  ///
  /// In en, this message translates to:
  /// **'Please enter subject name'**
  String get pleaseEnterSubjectName;

  /// No description provided for @pleaseEnterYourUserName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your User Name'**
  String get pleaseEnterYourUserName;

  /// No description provided for @pleaseEnterYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get pleaseEnterYourPassword;

  /// No description provided for @pleaseFillAllRequiredFieldsCorrectly.
  ///
  /// In en, this message translates to:
  /// **'Please fill all required fields correctly'**
  String get pleaseFillAllRequiredFieldsCorrectly;

  /// No description provided for @pleaseProvideAReasonForRejectingThisRequ.
  ///
  /// In en, this message translates to:
  /// **'Please provide a reason for rejecting this request. This will be sent to the faculty admin.'**
  String get pleaseProvideAReasonForRejectingThisRequ;

  /// No description provided for @pleaseSelectADay.
  ///
  /// In en, this message translates to:
  /// **'Please select a day'**
  String get pleaseSelectADay;

  /// No description provided for @pleaseSelectAFaculty.
  ///
  /// In en, this message translates to:
  /// **'Please select a faculty'**
  String get pleaseSelectAFaculty;

  /// No description provided for @pleaseSelectAHall.
  ///
  /// In en, this message translates to:
  /// **'Please select a hall'**
  String get pleaseSelectAHall;

  /// No description provided for @pleaseSelectAHallType.
  ///
  /// In en, this message translates to:
  /// **'Please select a hall type'**
  String get pleaseSelectAHallType;

  /// No description provided for @pleaseSelectATimeSlot.
  ///
  /// In en, this message translates to:
  /// **'Please select a time slot'**
  String get pleaseSelectATimeSlot;

  /// No description provided for @pleaseSelectDay.
  ///
  /// In en, this message translates to:
  /// **'Please select day'**
  String get pleaseSelectDay;

  /// No description provided for @pleaseSelectHallType.
  ///
  /// In en, this message translates to:
  /// **'Please select hall type'**
  String get pleaseSelectHallType;

  /// No description provided for @pleaseSelectPurpose.
  ///
  /// In en, this message translates to:
  /// **'Please select purpose'**
  String get pleaseSelectPurpose;

  /// No description provided for @pleaseSelectTimeSlot.
  ///
  /// In en, this message translates to:
  /// **'Please select time slot'**
  String get pleaseSelectTimeSlot;

  /// No description provided for @primary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get primary;

  /// No description provided for @primaryCollegeHalls.
  ///
  /// In en, this message translates to:
  /// **'Primary College Halls'**
  String get primaryCollegeHalls;

  /// No description provided for @primaryFaculty.
  ///
  /// In en, this message translates to:
  /// **'Primary Faculty'**
  String get primaryFaculty;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get processing;

  /// No description provided for @purpose.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get purpose;

  /// No description provided for @quickAccess.
  ///
  /// In en, this message translates to:
  /// **'Quick Access'**
  String get quickAccess;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'REJECTED'**
  String get rejected;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @rejectRequest.
  ///
  /// In en, this message translates to:
  /// **'Reject Request'**
  String get rejectRequest;

  /// No description provided for @rejectedRequests.
  ///
  /// In en, this message translates to:
  /// **'Rejected Requests'**
  String get rejectedRequests;

  /// No description provided for @rejectedRequestsWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Rejected requests will appear here'**
  String get rejectedRequestsWillAppearHere;

  /// No description provided for @rejectionReason.
  ///
  /// In en, this message translates to:
  /// **'Rejection Reason'**
  String get rejectionReason;

  /// No description provided for @requestApprovedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Request Approved Successfully'**
  String get requestApprovedSuccessfully;

  /// No description provided for @requestDetails.
  ///
  /// In en, this message translates to:
  /// **'Request Details'**
  String get requestDetails;

  /// No description provided for @requestHall.
  ///
  /// In en, this message translates to:
  /// **'Request Hall'**
  String get requestHall;

  /// No description provided for @requestStatus.
  ///
  /// In en, this message translates to:
  /// **'Request Status'**
  String get requestStatus;

  /// No description provided for @requestStatuse.
  ///
  /// In en, this message translates to:
  /// **'Request Statuse'**
  String get requestStatuse;

  /// No description provided for @requestDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Request deleted successfully!'**
  String get requestDeletedSuccessfully;

  /// No description provided for @requestFailed.
  ///
  /// In en, this message translates to:
  /// **'Request failed'**
  String get requestFailed;

  /// No description provided for @requestRejectedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Request rejected successfully!'**
  String get requestRejectedSuccessfully;

  /// No description provided for @requestSubmittedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Request submitted successfully!'**
  String get requestSubmittedSuccessfully;

  /// No description provided for @requestUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Request updated successfully!'**
  String get requestUpdatedSuccessfully;

  /// No description provided for @requests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get requests;

  /// No description provided for @requestsStatus.
  ///
  /// In en, this message translates to:
  /// **'Requests Status'**
  String get requestsStatus;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @reservationCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Reservation created successfully!'**
  String get reservationCreatedSuccessfully;

  /// No description provided for @reservations.
  ///
  /// In en, this message translates to:
  /// **'Reservations'**
  String get reservations;

  /// No description provided for @results.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get results;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// No description provided for @schedules.
  ///
  /// In en, this message translates to:
  /// **'Schedules'**
  String get schedules;

  /// No description provided for @science.
  ///
  /// In en, this message translates to:
  /// **'Science'**
  String get science;

  /// No description provided for @searchByHallNameOrNumber.
  ///
  /// In en, this message translates to:
  /// **'Search by hall name or number...'**
  String get searchByHallNameOrNumber;

  /// No description provided for @searchForFaculty.
  ///
  /// In en, this message translates to:
  /// **'Search for faculty'**
  String get searchForFaculty;

  /// No description provided for @selectAvailableHall.
  ///
  /// In en, this message translates to:
  /// **'Select Available Hall'**
  String get selectAvailableHall;

  /// No description provided for @selectFaculty.
  ///
  /// In en, this message translates to:
  /// **'Select Faculty'**
  String get selectFaculty;

  /// No description provided for @selectHallType.
  ///
  /// In en, this message translates to:
  /// **'Select Hall Type'**
  String get selectHallType;

  /// No description provided for @selectTimeSlot.
  ///
  /// In en, this message translates to:
  /// **'Select Time Slot'**
  String get selectTimeSlot;

  /// No description provided for @selectAnAvailableHall.
  ///
  /// In en, this message translates to:
  /// **'Select an available hall'**
  String get selectAnAvailableHall;

  /// No description provided for @selectCapacity.
  ///
  /// In en, this message translates to:
  /// **'Select capacity'**
  String get selectCapacity;

  /// No description provided for @selectInstructor.
  ///
  /// In en, this message translates to:
  /// **'Select instructor'**
  String get selectInstructor;

  /// No description provided for @selectTimePeriod.
  ///
  /// In en, this message translates to:
  /// **'Select time period'**
  String get selectTimePeriod;

  /// No description provided for @seminar.
  ///
  /// In en, this message translates to:
  /// **'Seminar'**
  String get seminar;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send Request'**
  String get sendRequest;

  /// No description provided for @shared.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get shared;

  /// No description provided for @sharedHalls.
  ///
  /// In en, this message translates to:
  /// **'Shared Halls'**
  String get sharedHalls;

  /// No description provided for @showFilters.
  ///
  /// In en, this message translates to:
  /// **'Show Filters'**
  String get showFilters;

  /// No description provided for @small.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get small;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @state.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get state;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @studySchedule.
  ///
  /// In en, this message translates to:
  /// **'Study Schedule'**
  String get studySchedule;

  /// No description provided for @submitRequestsForHallReservationsAndUsag.
  ///
  /// In en, this message translates to:
  /// **'Submit requests for hall reservations and usage'**
  String get submitRequestsForHallReservationsAndUsag;

  /// No description provided for @thereAreNoHallsAvailableAtTheMoment.
  ///
  /// In en, this message translates to:
  /// **'There are no halls available at the moment.'**
  String get thereAreNoHallsAvailableAtTheMoment;

  /// No description provided for @thisActionCannotBeUndone.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get thisActionCannotBeUndone;

  /// No description provided for @thisFieldIsRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get thisFieldIsRequired;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @timePeriod.
  ///
  /// In en, this message translates to:
  /// **'Time Period'**
  String get timePeriod;

  /// No description provided for @timeSlot.
  ///
  /// In en, this message translates to:
  /// **'Time Slot'**
  String get timeSlot;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @totalDistribution.
  ///
  /// In en, this message translates to:
  /// **'Total Distribution'**
  String get totalDistribution;

  /// No description provided for @totalFaculties.
  ///
  /// In en, this message translates to:
  /// **'Total Faculties'**
  String get totalFaculties;

  /// No description provided for @totalHalls.
  ///
  /// In en, this message translates to:
  /// **'Total Halls'**
  String get totalHalls;

  /// No description provided for @totalRequests.
  ///
  /// In en, this message translates to:
  /// **'Total Requests'**
  String get totalRequests;

  /// No description provided for @totalReservations.
  ///
  /// In en, this message translates to:
  /// **'Total Reservations:'**
  String get totalReservations;

  /// No description provided for @tourism.
  ///
  /// In en, this message translates to:
  /// **'Tourism'**
  String get tourism;

  /// No description provided for @trackYourHallBookingRequests.
  ///
  /// In en, this message translates to:
  /// **'Track your hall booking requests'**
  String get trackYourHallBookingRequests;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @tryAdjustingYourFilters.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your filters'**
  String get tryAdjustingYourFilters;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @types.
  ///
  /// In en, this message translates to:
  /// **'Types'**
  String get types;

  /// No description provided for @university.
  ///
  /// In en, this message translates to:
  /// **'University'**
  String get university;

  /// No description provided for @universityAdministrator.
  ///
  /// In en, this message translates to:
  /// **'University Administrator'**
  String get universityAdministrator;

  /// No description provided for @universityCenter.
  ///
  /// In en, this message translates to:
  /// **'University Center'**
  String get universityCenter;

  /// No description provided for @universityHallManagementSystem.
  ///
  /// In en, this message translates to:
  /// **'University Hall Management System'**
  String get universityHallManagementSystem;

  /// No description provided for @universityHallSystem.
  ///
  /// In en, this message translates to:
  /// **'University Hall System'**
  String get universityHallSystem;

  /// No description provided for @unknownFaculty.
  ///
  /// In en, this message translates to:
  /// **'Unknown Faculty'**
  String get unknownFaculty;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @unlockAccount.
  ///
  /// In en, this message translates to:
  /// **'Unlock Account'**
  String get unlockAccount;

  /// No description provided for @updateHall.
  ///
  /// In en, this message translates to:
  /// **'Update Hall'**
  String get updateHall;

  /// No description provided for @updateRequest.
  ///
  /// In en, this message translates to:
  /// **'Update Request'**
  String get updateRequest;

  /// No description provided for @updateHallInformation.
  ///
  /// In en, this message translates to:
  /// **'Update hall information'**
  String get updateHallInformation;

  /// No description provided for @updateYourBookingDetails.
  ///
  /// In en, this message translates to:
  /// **'Update your booking details'**
  String get updateYourBookingDetails;

  /// No description provided for @updating.
  ///
  /// In en, this message translates to:
  /// **'Updating...'**
  String get updating;

  /// No description provided for @userName.
  ///
  /// In en, this message translates to:
  /// **'User Name'**
  String get userName;

  /// No description provided for @userNameMustBeAtLeast3Characters.
  ///
  /// In en, this message translates to:
  /// **'User Name must be at least 3 characters'**
  String get userNameMustBeAtLeast3Characters;

  /// No description provided for @userDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'User deleted successfully'**
  String get userDeletedSuccessfully;

  /// No description provided for @userNameCannotStartOrEndWithSpaces.
  ///
  /// In en, this message translates to:
  /// **'User name cannot start or end with spaces'**
  String get userNameCannotStartOrEndWithSpaces;

  /// No description provided for @userNameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'User name is required'**
  String get userNameIsRequired;

  /// No description provided for @userNameMustNotExceed50Characters.
  ///
  /// In en, this message translates to:
  /// **'User name must not exceed 50 characters'**
  String get userNameMustNotExceed50Characters;

  /// No description provided for @userUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'User updated successfully'**
  String get userUpdatedSuccessfully;

  /// No description provided for @viewAssignedHalls.
  ///
  /// In en, this message translates to:
  /// **'View Assigned Halls'**
  String get viewAssignedHalls;

  /// No description provided for @viewMore.
  ///
  /// In en, this message translates to:
  /// **'View More'**
  String get viewMore;

  /// No description provided for @viewPrimaryHalls.
  ///
  /// In en, this message translates to:
  /// **'View Primary Halls'**
  String get viewPrimaryHalls;

  /// No description provided for @viewSchedule.
  ///
  /// In en, this message translates to:
  /// **'View Schedule'**
  String get viewSchedule;

  /// No description provided for @viewAllFacultiesAndTheirHalls.
  ///
  /// In en, this message translates to:
  /// **'View all faculties and their halls'**
  String get viewAllFacultiesAndTheirHalls;

  /// No description provided for @viewAllHallReservations.
  ///
  /// In en, this message translates to:
  /// **'View all hall reservations'**
  String get viewAllHallReservations;

  /// No description provided for @viewAllHalls.
  ///
  /// In en, this message translates to:
  /// **'View all halls'**
  String get viewAllHalls;

  /// No description provided for @viewAndManageRequests.
  ///
  /// In en, this message translates to:
  /// **'View and manage requests'**
  String get viewAndManageRequests;

  /// No description provided for @viewRequestsStatus.
  ///
  /// In en, this message translates to:
  /// **'View requests status'**
  String get viewRequestsStatus;

  /// No description provided for @weeklySchedule.
  ///
  /// In en, this message translates to:
  /// **'Weekly Schedule'**
  String get weeklySchedule;

  /// No description provided for @weeklyOccupancyPercentageForEachHallAcro.
  ///
  /// In en, this message translates to:
  /// **'Weekly occupancy percentage for each hall across different time slots'**
  String get weeklyOccupancyPercentageForEachHallAcro;

  /// No description provided for @welcomeToOctober6University.
  ///
  /// In en, this message translates to:
  /// **'Welcome to October 6 University'**
  String get welcomeToOctober6University;

  /// No description provided for @welcomeToTheFacultyOfEngineeringAdminist.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the Faculty of Engineering administration portal. Manage your halls, schedules, and requests efficiently.'**
  String get welcomeToTheFacultyOfEngineeringAdminist;

  /// No description provided for @welcomeToTheFacultyAdminPortal.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the faculty admin portal .'**
  String get welcomeToTheFacultyAdminPortal;

  /// No description provided for @welcomeToTheUniversityAdministrationPort.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the university administration portal. Manage faculties, halls and requests efficiently.'**
  String get welcomeToTheUniversityAdministrationPort;

  /// No description provided for @yourApprovedRequestsWillShowHere.
  ///
  /// In en, this message translates to:
  /// **'Your approved requests will show here'**
  String get yourApprovedRequestsWillShowHere;

  /// No description provided for @yourPendingRequestsWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Your pending requests will appear here'**
  String get yourPendingRequestsWillAppearHere;

  /// No description provided for @yourRequestIsBeingReviewedByTheAdmin.
  ///
  /// In en, this message translates to:
  /// **'Your request is being reviewed by the admin'**
  String get yourRequestIsBeingReviewedByTheAdmin;

  /// No description provided for @sAccountTheyWillNotBeAbleToAccessTheSyst.
  ///
  /// In en, this message translates to:
  /// **'s account? They will not be able to access the system.'**
  String get sAccountTheyWillNotBeAbleToAccessTheSyst;

  /// No description provided for @sAccountTheyWillRegainAccessToTheSystem.
  ///
  /// In en, this message translates to:
  /// **'s account? They will regain access to the system.'**
  String get sAccountTheyWillRegainAccessToTheSystem;

  /// No description provided for @thisFaculty.
  ///
  /// In en, this message translates to:
  /// **'This faculty'**
  String get thisFaculty;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @chooseLevelToContinue.
  ///
  /// In en, this message translates to:
  /// **'Choose a level to continue'**
  String get chooseLevelToContinue;

  /// No description provided for @certifiedSubject.
  ///
  /// In en, this message translates to:
  /// **'Certified Subject'**
  String get certifiedSubject;

  /// No description provided for @latestAvailableResources.
  ///
  /// In en, this message translates to:
  /// **'Latest Available Resources'**
  String get latestAvailableResources;

  /// No description provided for @noSubjectsAddedYet.
  ///
  /// In en, this message translates to:
  /// **'No subjects added yet'**
  String get noSubjectsAddedYet;

  /// No description provided for @addSubject.
  ///
  /// In en, this message translates to:
  /// **'Add Subject'**
  String get addSubject;

  /// No description provided for @addGroups.
  ///
  /// In en, this message translates to:
  /// **'Add Groups'**
  String get addGroups;

  /// No description provided for @levelAddedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Level added successfully'**
  String get levelAddedSuccessfully;

  /// No description provided for @levelUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Level updated successfully'**
  String get levelUpdatedSuccessfully;

  /// No description provided for @levelDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Level deleted successfully'**
  String get levelDeletedSuccessfully;

  /// No description provided for @subjectAddedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Subject added successfully'**
  String get subjectAddedSuccessfully;

  /// No description provided for @subjectUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Subject updated successfully'**
  String get subjectUpdatedSuccessfully;

  /// No description provided for @subjectDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Subject deleted successfully'**
  String get subjectDeletedSuccessfully;

  /// No description provided for @groupsAddedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Groups added successfully'**
  String get groupsAddedSuccessfully;

  /// No description provided for @groupUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Group updated successfully'**
  String get groupUpdatedSuccessfully;

  /// No description provided for @groupDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Group deleted successfully'**
  String get groupDeletedSuccessfully;

  /// No description provided for @instructorAddedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Instructor added successfully'**
  String get instructorAddedSuccessfully;

  /// No description provided for @instructorUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Instructor updated successfully'**
  String get instructorUpdatedSuccessfully;

  /// No description provided for @instructorDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Instructor deleted successfully'**
  String get instructorDeletedSuccessfully;

  /// No description provided for @departmentAddedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Department added successfully'**
  String get departmentAddedSuccessfully;

  /// No description provided for @departmentUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Department updated successfully'**
  String get departmentUpdatedSuccessfully;

  /// No description provided for @departmentDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Department deleted successfully'**
  String get departmentDeletedSuccessfully;

  /// No description provided for @facultyStaff.
  ///
  /// In en, this message translates to:
  /// **'Faculty Staff Member'**
  String get facultyStaff;

  /// No description provided for @certifiedDepartment.
  ///
  /// In en, this message translates to:
  /// **'Certified Department'**
  String get certifiedDepartment;

  /// No description provided for @group.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get group;

  /// No description provided for @canSelectMultipleLetters.
  ///
  /// In en, this message translates to:
  /// **'You can select one or more sections to add (up to 30 sections)'**
  String get canSelectMultipleLetters;

  /// No description provided for @addNewSubject.
  ///
  /// In en, this message translates to:
  /// **'Add New Subject'**
  String get addNewSubject;

  /// No description provided for @editSubject.
  ///
  /// In en, this message translates to:
  /// **'Edit Subject'**
  String get editSubject;

  /// No description provided for @clickToOpenSubjectsGroups.
  ///
  /// In en, this message translates to:
  /// **'Click to open subjects and groups'**
  String get clickToOpenSubjectsGroups;

  /// No description provided for @logisticsDetails.
  ///
  /// In en, this message translates to:
  /// **'Logistics Details'**
  String get logisticsDetails;

  /// No description provided for @groupsAndClassification.
  ///
  /// In en, this message translates to:
  /// **'Groups and Classification'**
  String get groupsAndClassification;

  /// No description provided for @selectLevel.
  ///
  /// In en, this message translates to:
  /// **'Select Level'**
  String get selectLevel;

  /// No description provided for @noSchedulesFound.
  ///
  /// In en, this message translates to:
  /// **'No schedules found'**
  String get noSchedulesFound;

  /// No description provided for @errorOccurred.
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get errorOccurred;

  /// No description provided for @noGroupsFound.
  ///
  /// In en, this message translates to:
  /// **'No groups found for this level.'**
  String get noGroupsFound;

  /// No description provided for @examSchedule.
  ///
  /// In en, this message translates to:
  /// **'Exam Schedule'**
  String get examSchedule;

  /// No description provided for @academicSchedule.
  ///
  /// In en, this message translates to:
  /// **'Academic Schedule'**
  String get academicSchedule;

  /// No description provided for @examMode.
  ///
  /// In en, this message translates to:
  /// **'Exam Mode'**
  String get examMode;

  /// No description provided for @academicMode.
  ///
  /// In en, this message translates to:
  /// **'Study Mode'**
  String get academicMode;

  /// No description provided for @midtermSchedule.
  ///
  /// In en, this message translates to:
  /// **'Midterm Schedule'**
  String get midtermSchedule;

  /// No description provided for @finalSchedule.
  ///
  /// In en, this message translates to:
  /// **'Final Schedule'**
  String get finalSchedule;

  /// No description provided for @timing.
  ///
  /// In en, this message translates to:
  /// **'Timing'**
  String get timing;

  /// No description provided for @registeredCount.
  ///
  /// In en, this message translates to:
  /// **'Registered Students'**
  String get registeredCount;

  /// No description provided for @hallsList.
  ///
  /// In en, this message translates to:
  /// **'Halls'**
  String get hallsList;

  /// No description provided for @examTiming.
  ///
  /// In en, this message translates to:
  /// **'Timing'**
  String get examTiming;

  /// No description provided for @levelTitle.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get levelTitle;

  /// No description provided for @selectWorkSystem.
  ///
  /// In en, this message translates to:
  /// **'Select work system to continue'**
  String get selectWorkSystem;

  /// No description provided for @academicModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly study schedules and lectures'**
  String get academicModeSubtitle;

  /// No description provided for @examModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Midterm and Final schedules'**
  String get examModeSubtitle;

  /// No description provided for @enterSystem.
  ///
  /// In en, this message translates to:
  /// **'Enter System'**
  String get enterSystem;

  /// No description provided for @viewMidtermSchedules.
  ///
  /// In en, this message translates to:
  /// **'View Midterm Schedules'**
  String get viewMidtermSchedules;

  /// No description provided for @viewFinalSchedules.
  ///
  /// In en, this message translates to:
  /// **'View Final Exam Schedules'**
  String get viewFinalSchedules;

  /// No description provided for @scheduleSummary.
  ///
  /// In en, this message translates to:
  /// **'Schedule Summary'**
  String get scheduleSummary;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @sessionType.
  ///
  /// In en, this message translates to:
  /// **'Session Type'**
  String get sessionType;

  /// No description provided for @periods.
  ///
  /// In en, this message translates to:
  /// **'Periods'**
  String get periods;

  /// No description provided for @reviewDataBeforeSave.
  ///
  /// In en, this message translates to:
  /// **'Make sure to review data before final save.'**
  String get reviewDataBeforeSave;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @confirmSelection.
  ///
  /// In en, this message translates to:
  /// **'Confirm Selection'**
  String get confirmSelection;

  /// No description provided for @downloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get downloadPdf;

  /// No description provided for @studyRequests.
  ///
  /// In en, this message translates to:
  /// **'Study Requests'**
  String get studyRequests;

  /// No description provided for @examRequests.
  ///
  /// In en, this message translates to:
  /// **'Exam Requests'**
  String get examRequests;

  /// No description provided for @manageStudyRequestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage hall reservation requests for lectures and classes'**
  String get manageStudyRequestsSubtitle;

  /// No description provided for @manageExamRequestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage and review hall reservation requests for exams'**
  String get manageExamRequestsSubtitle;

  /// No description provided for @browseLevelSchedulesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse study level schedules and halls'**
  String get browseLevelSchedulesSubtitle;

  /// No description provided for @browseStaffSchedulesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse faculty member schedules and halls'**
  String get browseStaffSchedulesSubtitle;

  /// No description provided for @searchFacultyMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Search for a faculty member'**
  String get searchFacultyMemberTitle;

  /// No description provided for @noFacultyMembersFound.
  ///
  /// In en, this message translates to:
  /// **'No faculty members found with this name.'**
  String get noFacultyMembersFound;

  /// No description provided for @confirmedBookings.
  ///
  /// In en, this message translates to:
  /// **'confirmed bookings'**
  String get confirmedBookings;

  /// No description provided for @requestSummary.
  ///
  /// In en, this message translates to:
  /// **'Request Summary'**
  String get requestSummary;

  /// No description provided for @dayLabel.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get dayLabel;

  /// No description provided for @timeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeLabel;

  /// No description provided for @selectedHalls.
  ///
  /// In en, this message translates to:
  /// **'selected halls'**
  String get selectedHalls;

  /// No description provided for @examHallRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam Hall Request'**
  String get examHallRequestTitle;

  /// No description provided for @examHallRequestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter midterm or final details to book halls'**
  String get examHallRequestSubtitle;

  /// No description provided for @finalExam.
  ///
  /// In en, this message translates to:
  /// **'Final Exam'**
  String get finalExam;

  /// No description provided for @pleaseCompleteExamFields.
  ///
  /// In en, this message translates to:
  /// **'Please complete all required exam fields'**
  String get pleaseCompleteExamFields;

  /// No description provided for @pleaseCompleteAllFieldsWithGroupsDepts.
  ///
  /// In en, this message translates to:
  /// **'Please complete all required fields and select groups and departments'**
  String get pleaseCompleteAllFieldsWithGroupsDepts;

  /// No description provided for @examHallRequestSentSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Exam hall reservation request sent successfully'**
  String get examHallRequestSentSuccessfully;

  /// No description provided for @failedToSendExamRequest.
  ///
  /// In en, this message translates to:
  /// **'Failed to send exam request'**
  String get failedToSendExamRequest;

  /// No description provided for @pleaseSelectDateAndTimeFirst.
  ///
  /// In en, this message translates to:
  /// **'Please select the date and time first'**
  String get pleaseSelectDateAndTimeFirst;

  /// No description provided for @pleaseCompleteAllRequiredData.
  ///
  /// In en, this message translates to:
  /// **'Please complete all required data'**
  String get pleaseCompleteAllRequiredData;

  /// No description provided for @noAvailableItems.
  ///
  /// In en, this message translates to:
  /// **'No items available'**
  String get noAvailableItems;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get searchHint;

  /// No description provided for @expectedStudentCount.
  ///
  /// In en, this message translates to:
  /// **'Expected number of students'**
  String get expectedStudentCount;

  /// No description provided for @switchSystem.
  ///
  /// In en, this message translates to:
  /// **'Switch System'**
  String get switchSystem;

  /// No description provided for @timingAndLocation.
  ///
  /// In en, this message translates to:
  /// **'Timing and Location'**
  String get timingAndLocation;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @failedToLoadExamRequests.
  ///
  /// In en, this message translates to:
  /// **'Failed to load exam requests'**
  String get failedToLoadExamRequests;

  /// No description provided for @examRequestsStatus.
  ///
  /// In en, this message translates to:
  /// **'Exam Requests Status'**
  String get examRequestsStatus;

  /// No description provided for @trackYourExamRequestsStatus.
  ///
  /// In en, this message translates to:
  /// **'Track the status of your hall reservation requests for exams'**
  String get trackYourExamRequestsStatus;

  /// No description provided for @accepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get accepted;

  /// No description provided for @dayAndDate.
  ///
  /// In en, this message translates to:
  /// **'Day and Date'**
  String get dayAndDate;

  /// No description provided for @examPeriod.
  ///
  /// In en, this message translates to:
  /// **'Exam Period'**
  String get examPeriod;

  /// No description provided for @students.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get students;

  /// No description provided for @rejectionReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Rejection Reason: '**
  String get rejectionReasonLabel;

  /// No description provided for @requestDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Request Date: '**
  String get requestDateLabel;

  /// No description provided for @deleteRequestConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this request?'**
  String get deleteRequestConfirmation;

  /// No description provided for @noRequestsCurrently.
  ///
  /// In en, this message translates to:
  /// **'No requests currently'**
  String get noRequestsCurrently;

  /// No description provided for @examRequestsWillBeShownHere.
  ///
  /// In en, this message translates to:
  /// **'Your exam requests will be shown here'**
  String get examRequestsWillBeShownHere;

  /// No description provided for @editExamRequest.
  ///
  /// In en, this message translates to:
  /// **'Edit Exam Request'**
  String get editExamRequest;

  /// No description provided for @examTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Exam Type'**
  String get examTypeLabel;

  /// No description provided for @startTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'From (Start)'**
  String get startTimeLabel;

  /// No description provided for @endTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'To (End)'**
  String get endTimeLabel;

  /// No description provided for @chooseSubject.
  ///
  /// In en, this message translates to:
  /// **'Choose Subject'**
  String get chooseSubject;

  /// No description provided for @chooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose Date'**
  String get chooseDate;

  /// No description provided for @chooseTime.
  ///
  /// In en, this message translates to:
  /// **'Choose Time'**
  String get chooseTime;

  /// No description provided for @hallsSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'Selected {count} halls'**
  String hallsSelectedCount(Object count);

  /// No description provided for @dayAutomaticallySelected.
  ///
  /// In en, this message translates to:
  /// **'Day automatically selected based on the chosen date'**
  String get dayAutomaticallySelected;

  /// No description provided for @startTime.
  ///
  /// In en, this message translates to:
  /// **'Start Time'**
  String get startTime;

  /// No description provided for @endTime.
  ///
  /// In en, this message translates to:
  /// **'End Time'**
  String get endTime;

  /// No description provided for @registeredStudentsCount.
  ///
  /// In en, this message translates to:
  /// **'Registered Students Count'**
  String get registeredStudentsCount;

  /// No description provided for @enterStudentCount.
  ///
  /// In en, this message translates to:
  /// **'Enter student count'**
  String get enterStudentCount;

  /// No description provided for @examDate.
  ///
  /// In en, this message translates to:
  /// **'Exam Date'**
  String get examDate;

  /// No description provided for @examDetails.
  ///
  /// In en, this message translates to:
  /// **'Exam Details'**
  String get examDetails;

  /// No description provided for @timingAndStudents.
  ///
  /// In en, this message translates to:
  /// **'Timing and Students'**
  String get timingAndStudents;

  /// No description provided for @examRequestStatus.
  ///
  /// In en, this message translates to:
  /// **'Exam Request Status'**
  String get examRequestStatus;

  /// No description provided for @trackExamRequests.
  ///
  /// In en, this message translates to:
  /// **'Track the status of your exam hall booking requests'**
  String get trackExamRequests;

  /// No description provided for @noFinalExamsFound.
  ///
  /// In en, this message translates to:
  /// **'No final exam schedules found currently.'**
  String get noFinalExamsFound;

  /// No description provided for @noMidtermExamsFound.
  ///
  /// In en, this message translates to:
  /// **'No midterm exam schedules found currently.'**
  String get noMidtermExamsFound;

  /// No description provided for @examScheduleTable.
  ///
  /// In en, this message translates to:
  /// **'Exam Schedule Table'**
  String get examScheduleTable;

  /// No description provided for @confirmRejection.
  ///
  /// In en, this message translates to:
  /// **'Confirm Rejection'**
  String get confirmRejection;

  /// No description provided for @enterRejectionReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Write rejection reason here...'**
  String get enterRejectionReasonHint;

  /// No description provided for @examRequestApprovedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Exam request approved and halls assigned successfully'**
  String get examRequestApprovedSuccessfully;

  /// No description provided for @examRequestRejectedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Exam request rejected successfully'**
  String get examRequestRejectedSuccessfully;

  /// No description provided for @chooseAvailableHalls.
  ///
  /// In en, this message translates to:
  /// **'Choose Available Halls'**
  String get chooseAvailableHalls;

  /// No description provided for @noAvailableHallsForRequest.
  ///
  /// In en, this message translates to:
  /// **'No available halls for this request'**
  String get noAvailableHallsForRequest;

  /// No description provided for @acceptAndAssignHalls.
  ///
  /// In en, this message translates to:
  /// **'Accept and Assign Halls'**
  String get acceptAndAssignHalls;

  /// No description provided for @effective.
  ///
  /// In en, this message translates to:
  /// **'Effective'**
  String get effective;

  /// No description provided for @academicLectureRequest.
  ///
  /// In en, this message translates to:
  /// **'Academic Lecture Request'**
  String get academicLectureRequest;

  /// No description provided for @academicLectureAccepted.
  ///
  /// In en, this message translates to:
  /// **'Academic Lecture Accepted'**
  String get academicLectureAccepted;

  /// No description provided for @student.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get student;

  /// No description provided for @studentsWithCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Students'**
  String studentsWithCount(Object count);

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear Search'**
  String get clearSearch;

  /// No description provided for @assignedHalls.
  ///
  /// In en, this message translates to:
  /// **'Assigned Halls'**
  String get assignedHalls;

  /// No description provided for @sharedWith.
  ///
  /// In en, this message translates to:
  /// **'Shared with'**
  String get sharedWith;

  /// No description provided for @doctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get doctor;

  /// No description provided for @subject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subject;

  /// No description provided for @deleteAllSchedules.
  ///
  /// In en, this message translates to:
  /// **'Delete All Schedules'**
  String get deleteAllSchedules;

  /// No description provided for @deleteAllBookings.
  ///
  /// In en, this message translates to:
  /// **'Delete All Bookings'**
  String get deleteAllBookings;

  /// No description provided for @generatingPdf.
  ///
  /// In en, this message translates to:
  /// **'Generating PDF file...'**
  String get generatingPdf;

  /// No description provided for @pleaseWaitPreparingSchedule.
  ///
  /// In en, this message translates to:
  /// **'Please wait while the schedule is being prepared and loaded'**
  String get pleaseWaitPreparingSchedule;

  /// No description provided for @errorRetrievingBuildingOccupancyData.
  ///
  /// In en, this message translates to:
  /// **'Unable to load occupancy data for this day. The server encountered an error. Please contact the system administrator.'**
  String get errorRetrievingBuildingOccupancyData;

  /// No description provided for @studyCapacity.
  ///
  /// In en, this message translates to:
  /// **'Study Capacity'**
  String get studyCapacity;

  /// No description provided for @examCapacity.
  ///
  /// In en, this message translates to:
  /// **'Exam Capacity'**
  String get examCapacity;

  /// No description provided for @deleteAllRequests.
  ///
  /// In en, this message translates to:
  /// **'Delete All Requests'**
  String get deleteAllRequests;

  /// No description provided for @areYouSureYouWantToDeleteAllRequests.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete all requests? This action is permanent and cannot be undone.'**
  String get areYouSureYouWantToDeleteAllRequests;

  /// No description provided for @allRequestsDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'All requests deleted successfully!'**
  String get allRequestsDeletedSuccessfully;

  /// No description provided for @failedToDeleteAllRequests.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete all requests'**
  String get failedToDeleteAllRequests;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}

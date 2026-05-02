import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:showphaze/main.dart';

class ApiUrls {
  static String get base => environmentBaseUrl;

  // Live url
  static String liveUrl = 'https://api-app.showphaze.com/mobile';
  // Dev url
  // static String socketUrl = 'https://devapi-app.showphaze.com';
  // static String socketUrl = 'https://lzns7dsz-8000.inc1.devtunnels.ms';
  static String get socketUrl => base.contains('dev')
      ? 'https://devapi-app.showphaze.com'
      : 'https://api-app.showphaze.com';

  static String devUrl = 'https://devapi-app.showphaze.com/mobile';

  // DEV Url
  // static String devUrl = 'http://3.99.73.60:8000/mobile';

  static String baseUrlV2 = '$base/api/v2/';
  static late final String googleBaseUrl;

  static void init() {
    googleBaseUrl = dotenv.env['GOOGLE_API_URL'] ?? '';
  }

  static String baseUrlV1 = '$base/api/v1/';

  static String baseUrlV3 = '$base/api/v3/';
  static String baseUrlV4 = '$base/api/v4/';
  static String baseUrlV5 = '$base/api/v5/';
  static String baseUrlV6 = '$base/api/v6/';

  static String getPositionFiles = "${baseUrlV4}getPositionFiles";
  static String bulkEditContractors = "${baseUrlV4}bulkEditContractors";
  static String bulkUpdatePOStatus = "${baseUrlV5}bulkUpdatePOStatus";
  static String resendCredentials = "${baseUrlV4}resendCredentials";
  static String getAllMedialFiles = "${baseUrlV4}getAllMedialFiles";
  static String uploadPositionFiles = "${baseUrlV4}uploadPositionFiles";
  static String deletePositionFile = "${baseUrlV4}deletePositionFile";
  static String usersStateData = "${baseUrlV4}usersStateData";
  static String getContractorAgreementsById =
      "${baseUrlV4}getContractorAgreementsById";
  static String getAgreementDocumentsForMobile =
      "${baseUrlV4}getAgreementDocumentsForMobile";

  static String signInContractor = '${baseUrlV2}signinContractor';

  static String getActiveCoordinators = "${baseUrlV2}getActiveCoordinators";

  static String logout = '${baseUrlV2}logOut';

  static String logOutFreelanceEc = '${baseUrlV5}LogOutFreelanceEc';

  static String addFreelanceECRate = '${baseUrlV4}addFreelanceECRate';

  static String freelanceEcPOGenerated = '${baseUrlV4}freelanceEcPOGenerated';

  static String getFreelanceEcExtraCompensationPODetails =
      '${baseUrlV4}getFreelanceEcExtraCompensationPODetails';

  static String updateFreelanceEcPOStatus =
      '${baseUrlV4}updateFreelanceEcPOStatus';

  static String updateProfileImageFreelanceEc =
      '${baseUrlV5}updateProfileImageFreelanceEc';

  static String getFreelanceEcNotifications =
      "${baseUrlV5}getFreelanceEcNotifications";

  static String sendSignupLinkViaSms = "${baseUrlV5}sendSignupLinkViaSms";

  static String getAllApprovedEventsOfFreelance =
      '${baseUrlV5}getAllApprovedEventsOfFreelance';

  static String refreshTokenContractor = '${baseUrlV1}refreshToken';

  static String editPersonalInfo =
      '${baseUrlV4}editPersonalInformation'; //editprofile screen(contractor  user)

  static String personalInfoV6 = '${baseUrlV6}addPersonalInformation';

  static String updateContractorSmsStatus =
      '${baseUrlV6}updateContractorSmsStatus';
  static String updateClientSmsStatus = '${baseUrlV6}updateClientSmsStatus';
  static String updateContractorAgreementStatus =
      '${baseUrlV6}updateContractorAgreementStatus';

  static String sendConsentSms = "${baseUrlV3}sendConsentSms";

  static String personalInfoV3 = '${baseUrlV3}addPersonalInformation';

  static String getAllAssignedUsersOfEvent =
      '${baseUrlV3}getAllAssignedUsersOfEvent';

  static String updateRateForMulPositions =
      '${baseUrlV3}updateRateForMulPositions';

  static String sendSms = '${baseUrlV4}sendSms';

  static String addEcsExtraComToEvent = '${baseUrlV4}addEcsExtraComToEvent';

  static String sendDirectEmails = "${baseUrlV4}sendDirectEmails";

  static String fetchSentSmsData = '${baseUrlV3}fetchSentSmsData';

  static String updateClient = '${baseUrlV1}updateClient';
  static String updateClientV4 = '${baseUrlV4}updateClient';

  static String updateProfile = '${baseUrlV2}updateProfile';

  static String addRoleInformation = '${baseUrlV2}addRoleInformation/';

  static String signupTemporaryContractor =
      "${baseUrlV6}signupTemporaryContractor";

  static String addContractorEmail =
      "${baseUrlV6}addContractorEmail?contractorId=";

  static String addCareerGoals = '${baseUrlV2}addCareerGoals/';

  static String addRoleExperience = '${baseUrlV2}addRoleExperience/';

  static String fetchPositions = '${baseUrlV1}fetchPositions';
  static String fetchPositionsV3 = '${baseUrlV3}fetchPositions';
  static String editEstimatePONumber = '${baseUrlV3}editEstimatePONumber';

  static String updatePositionForAppliedRate =
      '${baseUrlV1}updatePositionForAppliedRate';

  static String is2FAContractor = '${baseUrlV2}Is2FAContractor';

  static String is2FAFreelanceEc = '${baseUrlV5}Is2FAFreelanceEc';

  static String updateEcFreelance = '${baseUrlV5}updateEcFreelance';
  static String isTwoFactorAuthentication =
      '${baseUrlV1}IsTwoFactorAuthentication';

  static String viewOpportunities = '${baseUrlV2}viewOpportunities';
  static String getAppliedOpportunities = '${baseUrlV2}getAppliedOpportunities';
  static String getDeclinedOpportunities =
      '${baseUrlV2}getDeclinedOpportunities';
  static String sendOpportunity = '${baseUrlV2}sendOpportunity';
  static String sendOpportunityV3 = '${baseUrlV3}sendOpportunity';
  static String sendOpportunityToMulSessions =
      '${baseUrlV4}sendOpportunityToMulSessions';
  static String sendOpportunityAnywayMulSessions =
      '${baseUrlV4}sendOpportunityAnywayMulSessions';
  static String sendOpportunityAnyway = '${baseUrlV3}sendOpportunityAnyway';
  static String viewOpportunitiesAdminSide =
      '${baseUrlV2}viewOpportunitiesAdminSide';
  static String viewOpportunitiesV3 = '${baseUrlV3}viewOpportunities';
  static String toggleOpportunityResponse =
      '${baseUrlV3}toggleOpportunityResponse';
  static String toggleOpportunityResponseAnyway =
      '${baseUrlV3}toggleOpportunityResponseAnyway';
  static String getContractors = '${baseUrlV3}getContractors';
  // static String getContractorsV3 = '${baseUrlV3}getContractors';
  static String getAppliedContractors = '${baseUrlV2}getAppliedContractors?';

  static String getOpportunityById = '${baseUrlV2}getOpportunityById';

  static String updateOpportunityResponse =
      '${baseUrlV2}updateOpportunityResponse';
  static String updateOpportunityResponseV3 =
      '${baseUrlV3}updateOpportunityResponse';
  static String updateMulOpportunitiesResponse =
      '${baseUrlV3}updateMulOpportunitiesResponse';
  static String updateMulOpportunitiesResponseAnyWay =
      '${baseUrlV3}updateMulOpportunitiesResponseAnyWay';
  static String declineScheduleForMulDates =
      '${baseUrlV3}declineScheduleForMulDates';
  static String updateResponseAnyway = '${baseUrlV3}updateResponseAnyway';

  static String generateOTPForgotPasswordV2 =
      '${baseUrlV2}generateOTPForgotPassword';

  static String addTravelDays = "${baseUrlV4}addTravelDays";

  static String addUpdateClientContractorRates =
      "${baseUrlV4}addUpdateClientContractorRates";

  static String addClientPreferredRate = "${baseUrlV4}addClientPreferredRate";

  static String getReimbursementDeductionsForEvent =
      "${baseUrlV4}getReimbursementDeductionsForEvent";

  static String reimbursementAddedByAdmin =
      "${baseUrlV4}reimbursementAddedByAdmin";

  static String nonTaxableChargesAddedByAdmin =
      "${baseUrlV4}nonTaxableChargesAddedByAdmin";

  static String getReimbursementDeductionCategories =
      "${baseUrlV4}getReimbursementDeductionCategories";

  static String deleteReimbursementDeduction =
      "${baseUrlV4}deleteReimbursementDeduction";

  static String deleteReimbursementDeductionCategory =
      "${baseUrlV4}deleteReimbursementDeductionCategory";

  static String updateReimbursementDeduction =
      "${baseUrlV4}updateReimbursementDeduction";

  static String generateOTPForgotPasswordV1 =
      '${baseUrlV1}generateOTPForgotPassword';

  static String resendOtp = '${baseUrlV1}resendOtp';

  static String otpVerification = '${baseUrlV2}OtpVerification';

  static String verifyOtp = '${baseUrlV2}verifyOtpContractor';

  static String verifyOTPFreelanceEc = '${baseUrlV5}VerifyOTPFreelanceEc';

  static String resetPassword = '${baseUrlV2}resetPassword/';

  static String resetPasswordFreelanceEc =
      '${baseUrlV5}resetPasswordFreelanceEc/';

  static String resetPasswordClient = '${baseUrlV1}resetPassword/';

  static String deleteContractor = '${baseUrlV2}deleteContractor/';

  static String getNotifications = '${baseUrlV2}getNotifications/';

  static String getNotificationsCount =
      '${baseUrlV2}getNotifications?getNotificationCount=true';

  static String getFreelanceNotificationsCount =
      '${baseUrlV5}getFreelanceEcNotifications?getNotificationCount=true';

  static String updateFreelanceEcEmailPreference =
      "${baseUrlV5}updateFreelanceEcEmailPreference";

  static String updateNotificationStatus =
      '${baseUrlV2}updateNotificationStatus';

  static String getPositionsOfAssignedContractor =
      '${baseUrlV3}getPositionsOfAssignedContractor';

  static String sendGenerateSowForEvent = '${baseUrlV3}sendGenerateSowForEvent';

  static String getSinglePositionData = '${baseUrlV3}getSinglePositionData';
  static String POGenerated = '${baseUrlV3}POGenerated';
  static String SOWGenerated = '${baseUrlV3}SOWGenerated';
  static String updateIsPoDeduct = '${baseUrlV3}updateIsPoDeduct';
  static String rejectPO = '${baseUrlV3}rejectPO';
  static String acceptPO = '${baseUrlV3}acceptPO';
  static String poReGeneration = '${baseUrlV3}POReGeneration';
  static String POReGenStatus = '${baseUrlV3}POReGenStatus';
  static String getEventContractorsExcelSheet =
      '${baseUrlV3}getEventContractorsExcelSheet';
  static String addPositionsActualStartEndTime =
      '${baseUrlV3}addPositionsActualStartEndTime';

  static String signInFreelanceEC = "${baseUrlV5}SignInFreelanceEc";

  static String updateSmsStatusFreelanceEC =
      "${baseUrlV5}updateSmsStatusFreelanceEc";

  static String generateOTPForgotPasswordFreelanceEC =
      "${baseUrlV5}generateOTPForgotPasswordFreelanceEc";

  static String otpVerificationFreelanceEcForgotPassword =
      "${baseUrlV5}OtpVerificationFreelanceEcForgotPassword";

  static String getTenLatestLogsContractor = '${baseUrlV5}getTenLatestLogs';

  static String getAllFreelanceEC = "${baseUrlV5}getAllEcFreelancers";

  static String updateFreelanceEC = "${baseUrlV5}updateEcFreelance";

  static String deleteFreelanceEC = "${baseUrlV5}deleteEcFreelance";

  static String addFreelanceEC = "${baseUrlV5}addEcFreelancer";

  static String getEventContractorDetailsForPoV6 =
      '${baseUrlV6}getEventContractorDetailsForPo';
  static String getLatestSavedPOForContractorSide =
      '${baseUrlV3}getLatestSavedPOForContractorSide';

  static String getEventContractorDetailsForSowV6 =
      '${baseUrlV6}getEventContractorDetailsForSow';

  static String addIssues = '${baseUrlV2}addIssues';
  static String addPositionContractorSide =
      '${baseUrlV3}addPositionContractorSide';
  static String updatePositionContractorSide =
      '${baseUrlV3}updatePositionContractorSide';
  static String getMulPendingAppliedOpportunities =
      '${baseUrlV3}getMulPendingAppliedOpportunities';
  static String getPendingAppliedOpportunities =
      '${baseUrlV3}getPendingAppliedOpportunities';

  static String addReimbursement = '${baseUrlV3}addReimbursement';
  static String reimbursementAddedByContractor =
      '${baseUrlV4}reimbursementAddedByContractor';
  static String updateReimbursement = '${baseUrlV3}updateReimbursement';

  static String getAllReportedIssueOfContractor =
      '${baseUrlV2}getAllReportedIssueOfContractor';

  static String getContractorEventV2 = '${baseUrlV2}getContractorEvents';
  static String getContractorEventV3 = '${baseUrlV3}getContractorEvents';

  static String contentFiles = '${baseUrlV2}contentFiles';

  static String scheduleFiles = '${baseUrlV2}scheduleFiles';

  static String uploadScheduleFiles = '${baseUrlV2}uploadScheduleFiles';

  static String uploadContentFiles = '${baseUrlV2}uploadContentFiles';

  static String deleteScheduleFile = '${baseUrlV2}deleteScheduleFile';

  static String deleteContentFile = '${baseUrlV2}deleteContentFile';

  static String deleteAllContentFiles = '${baseUrlV2}deleteAllContentFiles';

  static String deleteAllScheduleFiles = '${baseUrlV2}deleteAllScheduleFiles';

  ///Create Event
  static String addContactInformation = '${baseUrlV2}addContactInformation';
  static String createContactInformation =
      '${baseUrlV2}createContactInformation';

  static String addEvent = '${baseUrlV1}addEvent';

  static String deleteEvent = '${baseUrlV1}deleteEvent';

  static String addSession = '${baseUrlV1}addSession';

  static String approveEvent = '${baseUrlV1}approveEvent';

  static String rejectEvent = '${baseUrlV1}rejectEvent';

  static String addSkippedSession = '${baseUrlV2}addSkippedSession';

  static String deleteSession = '${baseUrlV1}deleteSession';

  static String updateSessionData = '${baseUrlV1}updateSessionData';

  static String getSession = '${baseUrlV1}getSession';

  static String getSessionPositions = '${baseUrlV1}getSessionPositions';

  static String getSessionPositionsV4 = '${baseUrlV4}getSessionPositions';

  static String getSessionsOfSpecificEvent =
      '${baseUrlV1}getSessionsOfSpecificEvent';
  static String getSessionsOfSpecificEventV4 =
      '${baseUrlV4}getSessionsOfSpecificEvent';

  static String addPosition = '${baseUrlV1}addPosition';
  static String addSessionIdToEvent = '${baseUrlV1}addSessionIdToEvent';
  static String addPositionV3 = '${baseUrlV3}addPosition';
  static String addMultiplePositions = '${baseUrlV5}addMultiplePositions';

  static String updatePosition = '${baseUrlV1}updatePosition';
  static String getSubmittedConfiguredEstimate =
      '${baseUrlV3}getSubmittedConfiguredEstimate';

  static String addConfiguredEstimate = '${baseUrlV3}addConfiguredEstimate';
  static String addInvoiceType = '${baseUrlV3}addInvoiceType';
  static String getReimbursementAmount = '${baseUrlV3}getReimbursementAmount';

  static String editConfiguredEstimate = '${baseUrlV3}editConfiguredEstimate';
  static String updateConfiguredEstimateSubmission =
      '${baseUrlV3}updateConfiguredEstimateSubmission';
  static String updateConfiguredEstimateApproval =
      '${baseUrlV3}updateConfiguredEstimateApproval';
  static String deleteConfiguredEstimate =
      '${baseUrlV3}deleteConfiguredEstimate';

  static String updateSessionsPosition = '${baseUrlV3}updateSessionsPosition';
  static String updateMultiplePositions = '${baseUrlV5}updateMultiplePositions';
  static String updateMulSessionMulPositions =
      '${baseUrlV5}updateMulSessionMulPositions';

  static String isEventEditedAfterEstimate =
      '${baseUrlV3}isEventEditedAfterEstimate';

  // static String deletePosition = '${baseUrlV1}deletePosition';

  static String updateSubmittedKey = '${baseUrlV1}updateSubmittedKey';
  static String submitEventV3 = '${baseUrlV3}submitEvent';
  static String revisedEventEstimateGenerated =
      '${baseUrlV3}revisedEventEstimateGenerated';

  static String addLog = '${baseUrlV1}addLog';
  static String addEditLog = '${baseUrlV1}addEditLog';
  static String addEditLogV2 = '${baseUrlV2}addEditLog';
  static String getUserProfile = '${baseUrlV3}getUserProfile';
  static String getUserProfileFreelanceEc =
      '${baseUrlV5}getUserProfileFreelanceEc';

  static String newEstimateRequest = '${baseUrlV1}newEstimateRequest';

  static String addEventEstimate = '${baseUrlV1}addEventEstimate';
  static String getAllSubmittedEstimate = '${baseUrlV3}getAllSubmittedEstimate';
  static String getAllSubmittedInvoice = '${baseUrlV3}getAllSubmittedInvoice';
  static String submitInvoice = '${baseUrlV3}submitInvoice';
  static String approveRevisedEstimate = '${baseUrlV3}approveRevisedEstimate';
  static String submittedEstimate = '${baseUrlV3}submittedEstimate';
  static String updateHalfDayHours = '${baseUrlV3}updateHalfDayHours';
  static String updateEventTermsTax = '${baseUrlV3}update_Event_Terms_Tax';
  static String updateCaliforniaPositionDailyRate =
      '${baseUrlV3}updateCaliforniaPositionDailyRate';
  static String getSessionPositionsV3 = '${baseUrlV4}getSessionPositions';
  static String getPositionContractorSide =
      '${baseUrlV3}getPositionContractorSide';

  // Notes New Feature~
  static String getOneOnOneNotesOfAssignee =
      '${baseUrlV4}getOneOnOneNotesOfAssignee';
  static String getAssignedUsersOfEvent = '${baseUrlV4}getAssignedUsersOfEvent';
  static String getOneOnOneRooms = '${baseUrlV4}getOneOnOneRooms';
  static String getNotesUnreadCount = '${baseUrlV3}getNotesUnreadCount';
  static String getNotesNotifications = '${baseUrlV3}getNotesNotifications';
  static String getNotesPositions = '${baseUrlV3}getNotesPositions';

  ///client urls Api
  static String login = '${baseUrlV1}login';
  static String emailNotificationPreference =
      '${baseUrlV1}emailNotificationPreference';
  static String getNewEventsForClients = '${baseUrlV1}getNewEventsForClients';
  static String getNewEventsForClientsV3 = '${baseUrlV3}getNewEventsForClients';
  static String getSpecificSessionPositions =
      '${baseUrlV1}Get_Specific_Session_Positions';
  static String getAllEventsEstimate = '${baseUrlV1}getAllEventsEstimate';
  static String getAllEventsEstimateV3 = '${baseUrlV3}getAllEventsEstimate';
  static String getApprovedEventsOfSpecificClient =
      '${baseUrlV1}getApprovedEventsOfSpecificClient';
  static String getApprovedEventsOfSpecificClientV3 =
      '${baseUrlV3}getApprovedEventsOfSpecificClient';
  static String getTenLogsOfSpecificUser =
      '${baseUrlV1}getTenLogsOfSpecificUser';
  static String getSubmittedConfiguredEstimateClient =
      '${baseUrlV3}getSubmittedConfiguredEstimateClient';
  static String getInvoiceGeneratedConfiguredEstimate =
      '${baseUrlV3}getInvoiceGeneratedConfiguredEstimate';
  static String getSubmittedLatestConfigInvoice =
      '${baseUrlV3}getSubmittedLatestConfigInvoice';
  static String getAllDepositInvoice = '${baseUrlV3}getAllDepositInvoice';
  static String getLogsOfSpecificEvent = '${baseUrlV1}getLogsOfSpecificEvent';
  static String getLatestLogsOfEvent = '${baseUrlV1}getLatestLogsOfEvent';
  static String getAllEventsOfClient = '${baseUrlV1}getAllEventsOfClient';

  static String getAssignedContractorsOfEventClient =
      '${baseUrlV3}getAssignedContractorsOfEventClient';
  static String getEventInformation = '${baseUrlV1}getEventInformation';
  static String clientApproveEvent = '${baseUrlV1}clientApproveEvent';
  static String getEstimateComments = '${baseUrlV1}getEstimateComments';
  static String addEstimateComment = '${baseUrlV1}addEstimateComment';
  static String getEventsEstimateOfSpecificClient =
      '${baseUrlV1}getEventsEstimateOfSpecificClient';
  static String getEventsEstimateOfSpecificClientV3 =
      '${baseUrlV3}getEventsEstimateOfSpecificClient';

  static String updateEvent = '${baseUrlV1}updateEvent';
  static String clientApprovedTimeChange =
      '${baseUrlV3}clientApprovedTimeChange';

  static String updateContactInformation =
      '${baseUrlV1}updateContactInformation';

  // Raffle Api
  static String triggerRaffleNotification =
      '${baseUrlV2}triggerRaffleNotification';

  /// admin urls Api
  static String getAllAdminUsers = '${baseUrlV1}getAllAdminUsers';
  static String getAdminUser = '${baseUrlV1}getAdminUser';
  static String getAllClients = '${baseUrlV1}getAllClients';
  static String getAllClientsV4 = '${baseUrlV4}getAllClients';
  static String getClient = '${baseUrlV4}getClient';
  static String getAllCoordinators = '${baseUrlV1}getAllCoordinators';
  static String getCoordinator = '${baseUrlV2}getCoordinator';
  static String addAdmin = '${baseUrlV1}addAdmin';
  static String addCoordinator = '${baseUrlV1}addCoordinator';
  static String updateAdminUser = '${baseUrlV1}updateAdminUser';
  static String deleteAdminUser = '${baseUrlV1}deleteAdminUser';
  static String deleteClient = '${baseUrlV1}deleteClient';
  static String updateCoordinator = '${baseUrlV1}updateCoordinator';
  static String deleteCoordinator = '${baseUrlV1}deleteCoordinator';
  static String updateCoordinatorIsActive =
      '${baseUrlV1}updateCoordinatorIsActive';
  static String updateAdminIsActive = '${baseUrlV1}updateAdminIsActive';
  static String updateClientIsActive = '${baseUrlV1}updateClientIsActive';
  static String getAssignedEventsOfCoordinator =
      '${baseUrlV1}getAssignedEventsOfCoordinator';
  static String getAssignedContractorsForEvent =
      '${baseUrlV3}getAssignedContractorsForEvent';
  static String addClient = '${baseUrlV4}addClient';
  static String addClientV3 = '${baseUrlV3}addClient';
  static String addClientV4 = '${baseUrlV4}addClient';
  static String getAllContractors = '${baseUrlV4}getAllContractors';
  static String getAllContractorsOfAssignedCoordinator =
      '${baseUrlV2}getAllContractorsOfAssignedCoordinator';
  static String addOutsourcedContractor = '${baseUrlV5}addOutsourcedContractor';
  static String toggleOnboardingContractor =
      "${baseUrlV4}toggleOnboardingContractor";
  static String flagContractor = '${baseUrlV3}flagContractor';
  static String unFlagContractor = '${baseUrlV3}unFlagContractor';
  static String restrictContractor = '${baseUrlV3}restrictContractor';
  static String unRestrictContractor = '${baseUrlV3}unRestrictContractor';
  // static String getAllContractorsV3 = '${baseUrlV3}getAllContractors';
  static String getContractor = '${baseUrlV1}getContractor';
  static String getContractorById = '${baseUrlV2}getContractorById';
  static String getContractorByIdV5 = '${baseUrlV5}getContractorById';
  static String updateContractorIsActive =
      '${baseUrlV1}updateContractorIsActive';
  static String approveContractor = '${baseUrlV3}approveContractor';
  static String gustoApproveContractor = '${baseUrlV3}gustoApproveContractor';
  static String toggleGustoContractor = '${baseUrlV3}toggleGustoContractor';
  static String toggleADP = '${baseUrlV4}toggleADP';
  static String deleteContractors = '${baseUrlV3}deleteContractor';
  static String updateContractor =
      '${baseUrlV4}editPersonalInformation'; //editcontractor(admin  user)
  static String fetchPositionById = '${baseUrlV3}fetchPositionById';
  static String fetchPositionByName = '${baseUrlV1}fetchPositionByName';
  static String positionDelete = '${baseUrlV1}positionDelete';
  static String positionUpdate = '${baseUrlV1}positionUpdate';
  static String positionAdd = '${baseUrlV2}add_Position';
  static String updateIsActiveStatus = '${baseUrlV1}updateIsActiveStatus';
  static String getNewEventsForSuperAdmins =
      '${baseUrlV3}getNewEventsForSuperAdmins';
  static String getAllApprovedEvents = '${baseUrlV1}getAllApprovedEvents';
  static String getAllApprovedEventsV3 = '${baseUrlV3}getAllApprovedEvents';
  static String getAllApprovedEventsOfCoordinator =
      '${baseUrlV1}getAllApprovedEventsOfCoordinator';
  static String getAllApprovedEventsOfCoordinatorV2 =
      '${baseUrlV2}getAllApprovedEventsOfCoordinator';
  static String getNewEventsOfCoordinator =
      '${baseUrlV3}getNewEventsOfCoordinator';
  static String getSubmittedEstimatev3 = '${baseUrlV3}getSubmittedEstimate';
  static String getUnSubmittedEditedPositions =
      '${baseUrlV3}getUnSubmittedEditedPositions';
  static String getDraftAdminEvents = '${baseUrlV3}getDraftAdminEvents';
  static String getDraftClientEvents = '${baseUrlV3}getDraftClientEvents';

  static String getTextMessages = '${baseUrlV3}getTextMessages';
  static String addTextMessage = '${baseUrlV3}addTextMessage';
  static String updateTextMessage = '${baseUrlV3}updateTextMessage';
  static String deleteTextMessage = '${baseUrlV3}deleteTextMessage';

  static String approveSubmittedEstimate =
      '${baseUrlV3}approveSubmittedEstimate';
  static String toggleContractorsInitials =
      '${baseUrlV1}toggleContractorsInitials';
  static String getSecondaryClients = '${baseUrlV2}getSecondaryClients';

  // Super Admin Api
  static String getAllDeletedUsers = '${baseUrlV3}getAllDeletedUsers';
  static String recoverDeleteUser = '${baseUrlV3}recoverDeleteUser';
  static String checkDeletionEligibility =
      '${baseUrlV3}checkDeletionEligibility';
  static String permanentDeleteUser = '${baseUrlV3}permanentDeleteUser';
  static String getActiveClients = '${baseUrlV1}getActiveClients';
  static String getApprovedClients = '${baseUrlV3}getApprovedClients';
  static String assignSecondaryClients = '${baseUrlV2}assignSecondaryClients';
  static String toggleContractorType = '${baseUrlV6}toggleContractorType';
  static String uploadCertificateFile = '${baseUrlV3}uploadCertificateFile';
  static String emptyCertificateFiles = '${baseUrlV3}emptyCertificateFiles';
  static String get1099Contractors = '${baseUrlV3}get_1099_Contractors';
  static String getW2Contractors = '${baseUrlV3}get_w2_Contractors';
  static String getEventsForReports = '${baseUrlV3}getEventsForReports';
  static String getAllStates = '${baseUrlV3}getAllStates';
  static String exportExcelSheetWorkingHours =
      '${baseUrlV3}exportExcelSheetWorkingHours';

  static String getAllUsersByFilter = '${baseUrlV1}getAllUsersByFilter';

  static String assignCoordinator = '${baseUrlV2}assignCoordinator';
  static String cloneSession = '${baseUrlV3}cloneSession';
  static String removeCoordinator = '${baseUrlV2}removeCoordinator';
  static String sendPoPageUrl = '${baseUrlV1}sendPoPageUrl';
  static String sendPoPageUrlV3 = '${baseUrlV3}sendPoPageUrl';
  static String updatedIsGenerateSow = '${baseUrlV2}updatedIsGenerateSow';
  static String sendSowPageUrl = '${baseUrlV1}sendSowPageUrl';
  static String sendSowPageUrlV3 = '${baseUrlV3}sendSowPageUrl';

  static String updateContractorRateForSowV1 =
      '${baseUrlV1}updateContractorRateForSow';
  static String updateContractorRateForSow =
      '${baseUrlV2}updateContractorRateForSow';
  static String assignContractor = '${baseUrlV1}assignContractor';
  static String assignContractorV3 = '${baseUrlV3}assignContractor';
  static String assignContractorAnyway = '${baseUrlV3}assignContractorAnyway';
  static String getReportedIssues = '${baseUrlV2}getReportedIssues';
  static String getReportedIssueByContractorId =
      '${baseUrlV2}getReportedIssueByContractorId';
  static String assignClient = '${baseUrlV1}assignClient';

//   Chat url API
  static String getOneToOneChatRooms = '${baseUrlV3}getOneToOneChatRooms';
  static String getGroupChatRooms = '${baseUrlV4}getGroupChatRooms';
  static String getGroupMessages = '${baseUrlV4}getGroupMessages';
  static String getOneToOneMessages = '${baseUrlV2}getOneToOneMessages';
  static String createGroupChats = '${baseUrlV3}createGroupChats';
  static String getAllUsersAdminSide = '${baseUrlV2}getAllUsersAdminSide';
  static String getAllUsersClientSide = '${baseUrlV3}getAllUsersClientSide';
  static String getAllEventsForChat = '${baseUrlV3}getAllEventsForChat';
  static String getAllEventsOfCoordinator =
      '${baseUrlV3}getAllEventsOfCoordinator';
  static String getSingleChatRoom = '${baseUrlV3}getSingleChatRoom';
  static String updateChatRoom = '${baseUrlV3}updateChatRoom';
  static String addOneToOneChats = '${baseUrlV3}addOneToOneChats';

  //------------------------------New--------------------------------------//
  static String getAllPositionOfEvent = '${baseUrlV3}getAllPositionOfEvent';
  static String getAllEventsForNewTabAdmin =
      '${baseUrlV3}getAllEventsForNewTabAdmin';
  static String getAllEventsForNewTabClient =
      '${baseUrlV3}getAllEventsForNewTabClient';
  static String exportExcelSheetWithData =
      '${baseUrlV1}exportExcelSheetWithData';
  static String markEventComplete = '${baseUrlV1}markEventComplete';
  static String getNonHarassmentVideo = '${baseUrlV3}getNonHarassmentVideo';
  static String deleteMultiplePositions = '${baseUrlV5}deleteMultiplePositions';
  static String getNonHarassmentVideoAdminSide =
      '${baseUrlV3}getNonHarassmentVideoAdminSide';
  static String uploadNonHarassmentVideo =
      '${baseUrlV3}uploadNonHarassmentVideo';
  static String updateVideoStatus = '${baseUrlV3}updateVideoStatus';
  static String updateNonHarassmentVideo =
      '${baseUrlV3}updateNonHarassmentVideo';
  static String deleteNonHarassmentVideo =
      '${baseUrlV3}deleteNonHarassmentVideo';
  static String getAllUsers = '${baseUrlV4}getAllUsers';
  static String updateAssignedBy = '${baseUrlV1}updateAssignedBy';
  static String updateAssignedByV4 = '${baseUrlV4}updateAssignedBy';
  static String updateMulSessionsPosition =
      '${baseUrlV3}updateMulSessionsPosition';
  static String deletePartialEvent = '${baseUrlV3}deletePartialEvent';
  static String getGroupedContractors = '${baseUrlV3}getGroupedContractors';
  static String bookContractors = '${baseUrlV3}bookContractors';
  static String checkScheduledBookedDates =
      '${baseUrlV3}checkScheduledBookedDates';
  static String getSpecificPreBookContractors =
      '${baseUrlV3}getSpecificPreBookContractors';

  static String addInviteContractor = '${baseUrlV4}addInviteContractor';
  // static String addContractorV3 = '${baseUrlV3}addContractor';
  static String addContractor = '${baseUrlV6}addContractor';
  static String addProvisionalContractor =
      '${baseUrlV4}addProvisionalContractor';
  static String getContractorsOfOpportunity =
      '${baseUrlV3}getContractorsOfOpportunity';
  static String getAssignedContractorsOfPositions =
      '${baseUrlV3}getAssignedContractorsOfPositions';
  static String assignMultipleContractors =
      '${baseUrlV5}assignMultipleContractors';
  static String assignMultipleContractorsAnyway =
      '${baseUrlV5}assignMultipleContractorsAnyway';
  static String getDemoVideos = '${baseUrlV3}getDemoVideos';
  static String uploadDemoTutorialVideo = '${baseUrlV3}uploadDemoTutorialVideo';
  static String updateDemoVideo = '${baseUrlV3}updateDemoVideo';
  static String deleteDemoVideo = '${baseUrlV3}deleteDemoVideo';

// <------------------------------ Sheet Upload And Download ----------------------->
  static String submitEventBySheet = '${baseUrlV3}submitEventBySheet';
  static String getEventTimezone = '${baseUrlV3}getEventTimezone';
  static String getAddressForEvent = '${baseUrlV3}getAddressForEvent';

  static String deleteUserAccount = '${baseUrlV3}deleteUserAccount';

// <------------------------------ QR CODE ----------------------->
  static String getAllSessionsOfEventForQRCode =
      '${baseUrlV3}getAllSessionsOfEventForQRCode';
  static String getAllEventForQRCode = '${baseUrlV3}getAllEventForQRCode';
  static String getAllSessionDates = '${baseUrlV3}getAllSessionDates';
  static String shareQRCodeFile = '${baseUrlV3}shareQRCodeFile';
  static String shareAppQRCode = '${baseUrlV3}shareAppQRCode';
  static String fetchAssignedContractorPositions =
      '${baseUrlV3}fetchAssignedContractorPositions';
  static String updateCheckInCheckOut = '${baseUrlV3}updateCheckInCheckOut';
  static String addQRGenerateTimeLog = '${baseUrlV3}addQRGenerateTimeLog';
  static String retrieveQRGenerateTimeLogs =
      '${baseUrlV3}retrieveQRGenerateTimeLogs';

// <------------------------------ Manage Airport ----------------------->
  static String getAllAirports = '${baseUrlV3}getAllAirports';
  static String addAirport = '${baseUrlV3}addAirport';
  static String getAirports = '${baseUrlV3}getAirports';
  static String updateAirportStatus = '${baseUrlV3}updateAirportStatus';
  static String updateAirport = '${baseUrlV3}updateAirport';
  static String deleteAirport = '${baseUrlV3}deleteAirport';
  static String getAirportsBySearch = '${baseUrlV3}getAirportsBySearch';

  static String retrievePositionLogs = '${baseUrlV3}retrievePositionLogs';
  static String getReimbursementCategories =
      '${baseUrlV3}getReimbursementCategories';
  static String deleteReimbursementCategory =
      '${baseUrlV3}deleteReimbursementCategory';

  static String getThirdPartyContractors =
      "${baseUrlV4}getThirdPartyContractors";

  static String add3rdPartyOutSourceContractor =
      "${baseUrlV5}add3rdPartyOutSourceContractor";

  static String getRaffleEntries = '${baseUrlV3}getRaffleEntries';

  static String getQuoteRequests = '${baseUrlV3}getQuoteRequests';
  static String replyRequestQuote = '${baseUrlV3}replyRequestQuote';

  static String approveClient = '${baseUrlV3}approveClient';
  static String approveMultipleClient = '${baseUrlV3}approveMultipleClient';
  static String updateEmailPreference = '${baseUrlV3}updateEmailPreference';
  static String updateAdminEmailPreference =
      '${baseUrlV3}updateAdminEmailPreference';
  static String updateContractorEmailPreference =
      '${baseUrlV3}updateContractorEmailPreference';
  static String updateCoordinatorEmailPreference =
      '${baseUrlV3}updateCoordinatorEmailPreference';
  static String smartRedirect = '${baseUrlV3}smartRedirect';

  static String archiveEvent = '${baseUrlV3}archiveEvent';
  static String getSubmittedLatestConfigEstimate =
      '${baseUrlV3}getSubmittedLatestConfigEstimate';

  // --- Biometrics
  static String registerDevice = '${baseUrlV4}registerDevice';
  static String biometricLogin = '${baseUrlV4}biometricLogin';
  static String deleteDevice = '${baseUrlV4}deleteDevice';
  static String getUsersList = '${baseUrlV3}getUsersList';
  static String confirmPassword = '${baseUrlV4}confirmPassword';

  static String updateEventEditedByClient =
      '${baseUrlV3}updateEventEditedByClient';

  static String addExtraEmails = '${baseUrlV3}addExtraEmails';
  static String removeExtraEmails = '${baseUrlV3}removeExtraEmails';

  static String sendQuickReply = '${baseUrlV3}sendQuickReply';
  static String removeAssignedContractor =
      '${baseUrlV4}removeAssignedContractor';
  static String removeAssignedContractorAnyWay =
      '${baseUrlV4}removeAssignedContractorAnyWay';

  static String updatePositionTerms = '${baseUrlV3}updatePositionTerms';

  static String addPOData = '${baseUrlV4}addPOData';
  static String updateSavedPOStatus = '${baseUrlV5}updateSavedPOStatus';
  static String getSavedPOHistory = '${baseUrlV3}getSavedPOHistory';
  static String getAssignedFreelancersEcForEvent =
      '${baseUrlV4}getAssignedFreelancersEcForEvent';

  static String fetchNewRateList = '${baseUrlV4}fetchNewRateList';
  static String updateRateTierData = '${baseUrlV4}updateRateTierData';
  static String addRateListData = '${baseUrlV4}addRateListData';
  static String addRateListDataOnRefresh =
      '${baseUrlV4}addRateListDataOnRefresh';
  static String fetchRateListByCityForClientSide =
      '${baseUrlV4}fetchRateListByCityForClientSide';
  static String fetchNewRateListClientSide =
      '${baseUrlV4}fetchNewRateListClientSide';
  static String getTierCities = '${baseUrlV4}getTierCities';
  static String fetchRateListByCity = '${baseUrlV4}fetchRateListByCity';
  static String toggleClientVisibility = '${baseUrlV4}toggleClientVisibility';
  static String disableRateList = '${baseUrlV4}disableRateList';
  static String shareRateList = '${baseUrlV5}shareRateList';
  static String updateIncludeIntegrationRate =
      '${baseUrlV4}updateIncludeIntegrationRate';
  static String updateIsDefaultRateVisibleToClient =
      '${baseUrlV4}updateIsDefaultRateVisibleToClient';
  static String fetchNewRateListWithClientDetailsOnly =
      '${baseUrlV4}fetchNewRateListWithClientDetailsOnly';
  static String toggleTierVisibleKeys = '${baseUrlV4}toggleTierVisibleKeys';

  static String poPaymentScheduledStatus =
      '${baseUrlV4}POPaymentScheduledStatus';

  static String getSessionDetails = '${baseUrlV4}getSessionDetails';

  static String getCompanies = '${baseUrlV4}getCompanies';
  static String getCompanyUsers = '${baseUrlV4}getCompanyUsers';

  static String uploadProfileImageAndResume =
      '${baseUrlV2}uploadProfileImageAndResume';

  static String getEmailLinkData = '${baseUrlV3}getEmailLinkData';

  static String getContractorTypeLinks = '${baseUrlV5}getContractorTypeLinks';
  static String addContractorTypeLink = '${baseUrlV5}addContractorTypeLink';
  static String deleteContractorTypeLink =
      '${baseUrlV5}deleteContractorTypeLink';

  static String exportConsolidatedEventPayroll =
      '${baseUrlV6}reports/consolidated-event-payroll/export-csv';
  static String exportAssignedByUsersReport = '${baseUrlV5}reports/assignedBy';
  static String exportContractorList = '${baseUrlV6}reports/contractor-list';
  static String exportMultiEventPayroll =
      '${baseUrlV1}reports/multi-event-payroll/export-csv';
}

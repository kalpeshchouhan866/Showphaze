class ApiUrls {
  // Live url
  static String liveUrl = 'https://api-app.showphaze.com/mobile';
  // Dev url
  static String devUrl = 'https://devapi-app.showphaze.com/mobile';

  // DEV Url
  // static String devUrl = 'http://3.99.73.60:8000/mobile';

  static String baseUrlV2 = '$devUrl/api/v2/';

  static String baseUrlV1 = '$devUrl/api/v1/';

  static String signInContractor = '${baseUrlV2}signinContractor';

  static String logout = '${baseUrlV2}logOut';

  static String refreshTokenContractor = '${baseUrlV2}refreshTokenContractor';

  static String personalInfo = '${baseUrlV2}addPersonalInformation';

  static String updateClient = '${baseUrlV1}updateClient';

  static String updateProfile = '${baseUrlV2}updateProfile';

  static String addRoleInformation = '${baseUrlV2}addRoleInformation/';

  static String addCareerGoals = '${baseUrlV2}addCareerGoals/';

  static String addRoleExperience = '${baseUrlV2}addRoleExperience/';

  static String fetchPositions = '${baseUrlV1}fetchPositions';

  static String is2FAContractor = '${baseUrlV2}Is2FAContractor';

  static String isTwoFactorAuthentication =
      '${baseUrlV1}IsTwoFactorAuthentication';

  static String viewOpportunities = '${baseUrlV2}viewOpportunities';

  static String getOpportunityById = '${baseUrlV2}getOpportunityById';

  static String updateOpportunityResponse =
      '${baseUrlV2}updateOpportunityResponse';

  static String generateOTPForgotPasswordV2 =
      '${baseUrlV2}generateOTPForgotPassword';

  static String generateOTPForgotPasswordV1 =
      '${baseUrlV1}generateOTPForgotPassword';

  static String resendOtp = '${baseUrlV1}resendOtp';

  static String otpVerification = '${baseUrlV2}OtpVerification';

  static String verifyOtp = '${baseUrlV2}verifyOtpContractor';

  static String resetPassword = '${baseUrlV2}resetPassword/';

  static String resetPasswordClient = '${baseUrlV1}resetPassword/';

  static String deleteContractor = '${baseUrlV2}deleteContractor/';

  static String getNotifications = '${baseUrlV2}getNotifications/';

  static String updateNotificationStatus =
      '${baseUrlV2}updateNotificationStatus';

  static String getPositionsOfAssignedContractor =
      '${baseUrlV2}getPositionsOfAssignedContractor';

  static String getSinglePositionData = '${baseUrlV2}getSinglePositionData';

  static String getTenLatestLogsContractor =
      '${baseUrlV2}getTenLatestLogsContractor';

  static String getEventContractorDetailsForSow =
      '${baseUrlV2}getEventContractorDetailsForSow';

  static String getEventContractorDetailsForPo =
      '${baseUrlV2}getEventContractorDetailsForPo';

  static String addIssues = '${baseUrlV2}addIssues';

  static String getAllReportedIssueOfContractor =
      '${baseUrlV2}getAllReportedIssueOfContractor';

  static String getContractorEvents = '${baseUrlV2}getContractorEvents';

  static String contentFiles = '${baseUrlV2}contentFiles';

  static String scheduleFiles = '${baseUrlV2}scheduleFiles';

  static String uploadScheduleFiles = '${baseUrlV2}uploadScheduleFiles';

  static String uploadContentFiles = '${baseUrlV2}uploadContentFiles';

  static String deleteScheduleFile = '${baseUrlV2}deleteScheduleFile';

  static String deleteContentFile = '${baseUrlV2}deleteContentFile';

  ///Create Event
  static String addContactInformation = '${baseUrlV1}addContactInformation';

  static String addEvent = '${baseUrlV1}addEvent';

  static String addSession = '${baseUrlV1}addSession';

  static String addSkippedSession = '${baseUrlV2}addSkippedSession';

  static String deleteSession = '${baseUrlV1}deleteSession';

  static String updateSessionData = '${baseUrlV1}updateSessionData';

  static String getSession = '${baseUrlV1}getSession';

  static String getSessionPositions = '${baseUrlV1}getSessionPositions';

  static String getSessionsOfSpecificEvent =
      '${baseUrlV1}getSessionsOfSpecificEvent';

  static String addPosition = '${baseUrlV1}addPosition';

  static String updatePosition = '${baseUrlV1}updatePosition';

  static String isEventEditedAfterEstimate =
      '${baseUrlV1}isEventEditedAfterEstimate';

  static String deletePosition = '${baseUrlV1}deletePosition';

  static String updateSubmittedKey = '${baseUrlV1}updateSubmittedKey';

  static String addLog = '${baseUrlV1}addLog';

  static String newEstimateRequest = '${baseUrlV1}newEstimateRequest';

  ///client urls Api
  static String login = '${baseUrlV1}login';
  static String emailNotificationPreference =
      '${baseUrlV1}emailNotificationPreference';
  static String getNewEventsForClients = '${baseUrlV1}getNewEventsForClients';
  static String getSpecificSessionPositions =
      '${baseUrlV1}Get_Specific_Session_Positions';
  static String getAllEventsEstimate = '${baseUrlV1}getAllEventsEstimate';
  static String getApprovedEventsOfSpecificClient =
      '${baseUrlV1}getApprovedEventsOfSpecificClient';
  static String getTenLogsOfSpecificUser =
      '${baseUrlV1}getTenLogsOfSpecificUser';
  static String getLogsOfSpecificEvent = '${baseUrlV1}getLogsOfSpecificEvent';
  static String getLatestLogsOfEvent = '${baseUrlV1}getLatestLogsOfEvent';
  static String getAllEventsOfClient = '${baseUrlV1}getAllEventsOfClient';
  static String getEventInformation = '${baseUrlV1}getEventInformation';
  static String clientApproveEvent = '${baseUrlV1}clientApproveEvent';
  static String getEstimateComments = '${baseUrlV1}getEstimateComments';
  static String addEstimateComment = '${baseUrlV1}addEstimateComment';

  static String updateEvent = '${baseUrlV1}updateEvent';

  static String updateContactInformation =
      '${baseUrlV1}updateContactInformation';

  // Raffle Api
  static String triggerRaffleNotification =
      '${baseUrlV2}triggerRaffleNotification';

  /// admin urls Api
  static String getAllAdminUsers = '${baseUrlV1}getAllAdminUsers';
  static String getAdminUser = '${baseUrlV1}getAdminUser';
  static String getAllClients = '${baseUrlV1}getAllClients';
  static String getClient = '${baseUrlV1}getClient';
  static String getAllCoordinators = '${baseUrlV1}getAllCoordinators';
  static String getCoordinator = '${baseUrlV1}getCoordinator';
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
  static String addClient = '${baseUrlV1}addClient';
  static String getAllContractors = '${baseUrlV1}getAllContractors';
  static String getContractor = '${baseUrlV1}getContractor';
  static String updateContractorIsActive =
      '${baseUrlV1}updateContractorIsActive';
  static String approveContractor = '${baseUrlV2}approveContractor';
  static String deleteContractors = '${baseUrlV2}deleteContractor';
  static String updateContractor = '${baseUrlV2}addPersonalInformation';
  static String fetchPositionById = '${baseUrlV1}fetchPositionById';
  static String fetchPositionByName = '${baseUrlV1}fetchPositionByName';
  static String positionDelete = '${baseUrlV1}positionDelete';
  static String positionUpdate = '${baseUrlV1}positionUpdate';
  static String positionAdd = '${baseUrlV1}add_Position';
  static String updateIsActiveStatus = '${baseUrlV1}updateIsActiveStatus';
  static String getNewEventsForSuperAdmins = '${baseUrlV1}getNewEventsForSuperAdmins';
  static String assignCoordinator = '${baseUrlV1}assignCoordinator';
  static String removeCoordinator = '${baseUrlV1}removeCoordinator';
  
}

class StoreAllFormDataResponce {
  String code;
  String message;
  List<dynamic> aRemoteFormIDs;
  ARemoteCaseIDs aRemoteCaseIDs;

  StoreAllFormDataResponce({
    required this.code,
    required this.message,
    required this.aRemoteFormIDs,
    required this.aRemoteCaseIDs,
  });

}

class ARemoteCaseIDs {
  int iRemoteEntryId;
  int iLocalEntryId;

  ARemoteCaseIDs({
    required this.iRemoteEntryId,
    required this.iLocalEntryId,
  });

}

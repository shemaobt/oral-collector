typedef RecordingFilter = ({
  String? genreId,
  String? subcategoryId,
  String? storytellerId,
  String? userId,
  bool onlyNeedsCleaning,
});

const RecordingFilter noRecordingFilter = (
  genreId: null,
  subcategoryId: null,
  storytellerId: null,
  userId: null,
  onlyNeedsCleaning: false,
);

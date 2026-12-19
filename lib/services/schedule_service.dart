import 'dart:async';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tktts_schedule/get_background_l10n.dart';
import 'package:tktts_schedule/models/data_base.dart';
import 'package:tktts_schedule/services/auditory_service.dart';
import 'package:tktts_schedule/services/calls_service.dart';
import 'package:tktts_schedule/services/couple_service.dart';
import 'package:tktts_schedule/services/group_service.dart';
import 'package:tktts_schedule/services/notifications/android_notification_service.dart';
import 'package:tktts_schedule/services/schedule_object_service.dart';
import 'package:tktts_schedule/services/teacher_service.dart';
import 'package:tktts_schedule/models/schedule_object.dart';
import 'package:tktts_schedule/storage_service.dart';
import 'package:tktts_schedule/ui_models/auditory_model.dart';
import 'package:tktts_schedule/ui_models/base_model.dart';
import 'package:tktts_schedule/ui_models/group_model.dart';
import 'package:tktts_schedule/ui_models/model_type.dart';
import 'package:tktts_schedule/ui_models/receipt_type.dart';
import 'package:tktts_schedule/ui_models/road_map.dart';
import 'package:tktts_schedule/ui_models/schedule_object_metadata.dart';
import 'package:tktts_schedule/ui_models/show_type.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/ui_models/teacher_model.dart';

class ScheduleService {
  final groupService = GroupService();
  final teacherService = TeacherService();
  final auditoryService = AuditoryService();
  final callService = CallService();
  final coupleService = CoupleService();
  ScheduleObject? selectedObject;
  ScheduleObjectMetadata<BaseModel>? _currentModel;
  List<ScheduleObject> objects = [];
  ValueNotifier<ScheduleObjectMetadata<BaseModel>?> currentModelNotifier = ValueNotifier(null);
  late ValueNotifier<ScheduleObject?> selectedObjectNotifier;
  late ValueNotifier<ShowType> showTypeNotifier;
  late ValueNotifier<DateTime?> selectedDateNotifier;
  final ValueNotifier<bool> isUpdatingNotifier = ValueNotifier<bool>(false);
  int _loadToken = 0;

  DateTime? _selectedDate;
  ShowType _showType = ShowType.all;
  DataBase dataBase = DataBase();
  Future<void> Function(ScheduleObject? object, Future<void> Function()? action)? onChangeModel;

  ScheduleService(this.onChangeModel){
    _selectedDate = SessionInfo.instance.userInfo.roadMap?.selectedDate;
    selectedObjectNotifier = ValueNotifier(selectedObject);
    showTypeNotifier = ValueNotifier(_showType);
    selectedDateNotifier = ValueNotifier(SessionInfo.instance.userInfo.roadMap?.selectedDate);
  }

  ScheduleObjectMetadata<BaseModel>? get currentModel => _currentModel;
  set currentModel(ScheduleObjectMetadata<BaseModel>? value){
    _currentModel = value;
    currentModelNotifier.value = value;
    if(currentModel != null && !currentModel!.object.groupedRawLessons.keys.contains(_selectedDate)){
      DateTime? value = currentModel!.object.groupedRawLessons.keys.firstOrNull;
      _selectedDate = value;
      selectedDateNotifier.value = value;
      SessionInfo.instance.userInfo.roadMap?.selectedDate = value;
    }
    changeShow(type: _showType);
  }

  set selectedDate(DateTime? value){
    _selectedDate = value;
    selectedDateNotifier.value = value;
    SessionInfo.instance.userInfo.roadMap?.selectedDate = value;
    if(showType == ShowType.singleDay){
      changeShow(type: showType);
    }
  }

  ShowType get showType => _showType;
  set showType(ShowType showType) {
    _showType = showType;
    showTypeNotifier.value = showType;
    SessionInfo.instance.userInfo.showType = showType;
    unawaited(StorageService.instance.saveUserInfo(SessionInfo.instance.userInfo));
    changeShow(type: _showType);
  }


  Future uploadSchedule({ScheduleObject? object}) async {
    final target = object ?? selectedObject ?? currentModel?.object.scheduleObject;
    if (target == null) return;

    if (target is Group) {
      await changeModelToGroup(id: target.id);
    } else if (target is Auditory) {
      await changeModelToAuditory(id: target.id);
    } else if (target is Teacher) {
      await changeModelToTeacher(id: target.id);
    }
  }

  Future<bool> uploadScheduleSearch(ValueChanged<ScheduleObject?> onScheduleObjectSelected) async {
    final results = await Future.wait([
      groupService.getMany(),
      teacherService.getMany(),
      auditoryService.getMany(),
      callService.getMany(true),
    ]);

    final List<ScheduleObject> groups = (results[0] as ScheduleObjectMetadata<List<ScheduleObject>>).object;
    final List<ScheduleObject> teachers = (results[1] as ScheduleObjectMetadata<List<ScheduleObject>>).object;
    final List<ScheduleObject> auditories = (results[2] as ScheduleObjectMetadata<List<ScheduleObject>>).object;
    objects = [...groups, ...teachers, ...auditories];
    objects.sort(compareObjects);
    if(objects.isNotEmpty && SessionInfo.instance.userInfo.saveRoadMap){
      await changeModel(SessionInfo.instance.userInfo.roadMap);
    }
    return objects.isNotEmpty;
  }

  Future changeModelToAuditory({required int id, bool changeSelection = true}) async {
    await baseChangeModel<Auditory>(id: id, changeSelection: changeSelection);
  }

  Future changeModelToGroup({required int id, bool changeSelection = true}) async {
    await baseChangeModel<Group>(id: id, changeSelection: changeSelection);
  }

  Future changeModelToTeacher({required int id, bool changeSelection = true}) async {
    await baseChangeModel<Teacher>(id: id, changeSelection: changeSelection);
  }

  Future baseChangeModel<T extends ScheduleObject>({required int id, bool changeSelection = true}) async {
    if(onChangeModel == null) return;
    final currentToken = ++_loadToken;
    final obj = objects.whereType<T>().firstWhereOrNull((obj) => obj.id == id);
    await onChangeModel!(obj, () async {
      if(obj == null) return;
      final model = await getService<T>().get(id: id);
      if (currentToken != _loadToken) return;
      model.object.scheduleObject = obj;
      if(changeSelection){
        SessionInfo.instance.userInfo.changeSelection(obj);
      }
      currentModel = model;
    });
  }

  Future changeModel(RoadMap? roadMap, { bool changeSelection = false }) async {
    if(roadMap == null){
      currentModel = null;
      if(onChangeModel != null){
        await onChangeModel!(null, null);
      }
      return;
    }

    selectedDate = roadMap.selectedDate;

    switch(roadMap.type){
      case ModelType.auditory:
        await changeModelToAuditory(id: roadMap.id, changeSelection: changeSelection);
      break;
      case ModelType.teacher:
        await changeModelToTeacher(id: roadMap.id, changeSelection: changeSelection);
      break;
      case ModelType.group:
        await changeModelToGroup(id: roadMap.id, changeSelection: changeSelection);
      break;
    }
  }

  Future updateSchedule() async {
    if (isUpdatingNotifier.value) return;

    final target = currentModel?.object.scheduleObject;
    if (target == null) return;

    ScheduleObjectService? service;
    if (target is Group) {
      service = groupService;
    } else if (target is Auditory) {
      service = auditoryService;
    } else if (target is Teacher) {
      service = teacherService;
    }
    if (service == null) return;

    isUpdatingNotifier.value = true;
    try {
      final result = await service.get(id: target.id);
      if (result.receiptType == ReceiptType.mock) return;

      currentModel = result;
    } finally {
      isUpdatingNotifier.value = false;
    }
  }

  void changeShow({required ShowType type}){
    if(_currentModel == null){
      return;
    }
    final model = _currentModel!.object;
    switch(type){
      case ShowType.all:
        model.setLessonsToShow(model.lessons);
      break;
      case ShowType.today:
        model.setLessonsToShow(model.lessons.where((element) => dateEquals(element.couple.date, DateTime.now())).toList());
      break;
      case ShowType.fromToday:
        model.setLessonsToShow(model.lessons.where((element) => dateGreaterOrEquals(element.couple.date, DateTime.now())).toList());
      break;
      case ShowType.singleDay:
        _selectedDate ??= model.groupedRawLessons.keys.firstOrNull;
        selectedDateNotifier.value = _selectedDate;
        if(_selectedDate == null) return;
        model.setLessonsToShow(model.lessons.where((element) => dateEquals(element.couple.date, _selectedDate!)).toList());
      break;
    }
  }

  Future updateFavorites({SessionInfo? sessionInfo}) async{
    final session = sessionInfo ?? SessionInfo.instance;

    if (session.userInfo.favoriteGroups.isNotEmpty) {
      await _updateByIds(session.userInfo.favoriteGroups, groupService, 1);
    }
    if (session.userInfo.favoriteAuditories.isNotEmpty) {
      await _updateByIds(session.userInfo.favoriteAuditories, auditoryService, 2);
    }
    if (session.userInfo.favoriteTeachers.isNotEmpty) {
      await _updateByIds(session.userInfo.favoriteTeachers, teacherService, 3);
    }
  }
  Future<void> _updateByIds(Iterable<int> ids, ScheduleObjectService service, int k) async {
    for (final id in ids) {
      final model = await service.get(id: id);
      final l10n = getBackgroundL10n(SessionInfo.instance.appSettings.localy);
      final title = switch (model.object.modelType) {
        ModelType.group => l10n.scheduleUpdateGroup(model.object.scheduleObject.name),
        ModelType.auditory => l10n.scheduleUpdateAuditory(model.object.scheduleObject.name),
        ModelType.teacher => l10n.scheduleUpdateTeacher(model.object.scheduleObject.name),
      };
      if (model.receiptType == ReceiptType.api && (model.changes.$1.isNotEmpty || model.changes.$2.isNotEmpty)) {
        await AndroidNotificationService.showScheduleChanged(
          id: model.object.scheduleObject.id + 10_000 * k,
          title: title,
          body: '${l10n.removed}: ${model.changes.$1.length}\n${l10n.added}: ${model.changes.$2.length}',
          targetId: model.object.scheduleObject.id,
          targetType: model.object.modelType,
          name: model.object.scheduleObject.name,
          changes: model.changes
        );
      }
    }
  }

  int _getTypeWeight(ScheduleObject obj) {
    if (obj is Group) return 1;
    if (obj is Teacher) return 2;
    if (obj is Auditory) return 3;
    return 4;
  }

  Future<void> update(BaseModel model) async {
    if (model is GroupModel) {
      await groupService.update(model);
    } else if (model is AuditoryModel) {
      await auditoryService.update(model);
    } else if (model is TeacherModel) {
      await teacherService.update(model);
    }
  }

  ScheduleObjectService getService<T extends ScheduleObject>(){
    return switch(T){
      const (Group) => groupService as ScheduleObjectService,
      const (Teacher) => teacherService as ScheduleObjectService,
      const (Auditory) => auditoryService as ScheduleObjectService,
      _ => throw Exception("Unsupported model type")
    };
  }

  bool _isFavorite(ScheduleObject obj) =>
    SessionInfo.instance.userInfo.isFavorite(obj);

  int compareObjects(ScheduleObject a, ScheduleObject b) {
    final aFav = _isFavorite(a);
    final bFav = _isFavorite(b);
    if (aFav != bFav) {
      return aFav ? -1 : 1;
    }
    
    final aType = _getTypeWeight(a);
    final bType = _getTypeWeight(b);
    if (aType != bType) {
      return aType.compareTo(bType);
    }

    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }
  
  static bool dateEquals(DateTime a, DateTime b) =>
    a.day == b.day && a.month == b.month && a.year == b.year;
  
  bool dateGreaterOrEquals(DateTime a, DateTime b) =>
    a.year > b.year || a.year == b.year && ((a.day >= b.day && a.month == b.month) || (a.month > b.month));
}
import 'package:flutter/material.dart';

import '../../../../core/services/api_service/api_client.dart';
import '../../../../core/services/api_service/response_model.dart';
import '../../../../core/services/api_service/urls.dart';
import '../../../../core/shared/widgets.dart';
import '../../data/task_model.dart';
import '../widgets/custom_widgets.dart';

class CancelledTaskListScreen extends StatefulWidget {
  const CancelledTaskListScreen({super.key});

  @override
  State<CancelledTaskListScreen> createState() => _CancelledTaskListScreenState();
}

class _CancelledTaskListScreenState extends State<CancelledTaskListScreen> {
  bool _getCancelledTasksInProgress = false;
  List<TaskModel> _cancelledTaskList = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _getCancelledTaskList();
    });
  }
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ListView.builder(
        itemCount: _cancelledTaskList.length,
        itemBuilder: (context, index) {
          return TaskCard(
            taskType: TaskType.cancelled,
            taskModel: _cancelledTaskList[index],
            onStatusUpdate: () {
              _getCancelledTaskList();
            },
          );
        },
      ),
    );
  }

  Future<void> _getCancelledTaskList() async {
    _getCancelledTasksInProgress = true;
    setState(() {});

    NetworkResponse response = await ApiClient
        .getRequest(url: Urls.getCancelledTasksUrl);

    if (response.isSuccess) {
      List<TaskModel> list = [];
      for (Map<String, dynamic> jsonData in response.body!['data']) {
        list.add(TaskModel.fromJson(jsonData));
      }
      _cancelledTaskList = list;
    } else {
      showSnackBarMessage(context, response.errorMessage!);
    }

    _getCancelledTasksInProgress = false;
    setState(() {});
  }
}


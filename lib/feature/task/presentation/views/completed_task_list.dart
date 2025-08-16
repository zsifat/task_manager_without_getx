import 'package:flutter/material.dart';

import '../../../../core/services/api_service/api_client.dart';
import '../../../../core/services/api_service/response_model.dart';
import '../../../../core/services/api_service/urls.dart';
import '../../../../core/shared/widgets.dart';
import '../../data/task_model.dart';
import '../widgets/custom_widgets.dart';

class CompletedTaskListScreen extends StatefulWidget {
  const CompletedTaskListScreen({super.key});

  @override
  State<CompletedTaskListScreen> createState() => _CompletedTaskListScreenState();
}

class _CompletedTaskListScreenState extends State<CompletedTaskListScreen> {
  bool _getCompletedTasksInProgress = false;
  List<TaskModel> _completeTaskList = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _getCompletedTaskList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ListView.builder(
        itemCount: _completeTaskList.length,
        itemBuilder: (context, index) {
          return TaskCard(
            taskType: TaskType.completed,
            taskModel: _completeTaskList[index],
            onStatusUpdate: () {
              _getCompletedTaskList();
            },
          );
        },
      ),
    );
  }

  Future<void> _getCompletedTaskList() async {
    _getCompletedTasksInProgress = true;
    setState(() {});

    NetworkResponse response = await ApiClient
        .getRequest(url: Urls.getCompletedTasksUrl);

    if (response.isSuccess) {
      List<TaskModel> list = [];
      for (Map<String, dynamic> jsonData in response.body!['data']) {
        list.add(TaskModel.fromJson(jsonData));
      }
      _completeTaskList = list;
    } else {
      showSnackBarMessage(context, response.errorMessage!);
    }

    _getCompletedTasksInProgress = false;
    setState(() {});
  }
}

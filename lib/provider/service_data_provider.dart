import 'dart:async';
import 'dart:developer';
import 'package:eaticket_kitchen_app/models/service_data.dart';
import 'package:eaticket_kitchen_app/service/http_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ServiceDataNotifier extends StateNotifier<List<ServiceData>?> {
  ServiceDataNotifier() : super([]);
  final httpService = HTTPService();
  Timer? _pollingTimer;

  void updateServiceData(BuildContext context) async {
    final newData = await httpService.fetchServiceData(context);
    
    // Only update state if data has actually changed
    if (!_isDataEqual(state, newData)) {
      log('Service data changed, updating UI');
      state = newData;
    } else {
      log('Service data unchanged, skipping UI update');
    }
  }

  bool _isDataEqual(List<ServiceData>? current, List<ServiceData>? newData) {
    if (current == null && newData == null) return true;
    if (current == null || newData == null) return false;
    if (current.length != newData.length) return false;
    
    for (int i = 0; i < current.length; i++) {
      if (current[i].ticketType != newData[i].ticketType ||
          current[i].mealName != newData[i].mealName ||
          current[i].stockNum != newData[i].stockNum ||
          current[i].reservationJr != newData[i].reservationJr ||
          current[i].reservationSr != newData[i].reservationSr ||
          current[i].predictedSales != newData[i].predictedSales) {
        return false;
      }
    }
    return true;
  }

  void startPolling(BuildContext context) {
    log('Starting service data polling every 1 second');
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        updateServiceData(context);
      } else {
        timer.cancel();
      }
    });
  }

  void stopPolling() {
    log('Stopping service data polling');
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  // void updateServiceData2(BuildContext context) async {
  //   state = [
  //     ServiceData(
  //         mealName: 'mealName',
  //         stockNum: 0,
  //         reservationJr: 0,
  //         reservationSr: 0,
  //         predictedSales: 0)
  //   ];
  // }
}

final serviceDataListProvider =
    StateNotifierProvider<ServiceDataNotifier, List<ServiceData>?>(
        (ref) => ServiceDataNotifier());

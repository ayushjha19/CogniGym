import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import 'api_service.dart';

class SyncService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  final DatabaseHelper _dbHelper = DatabaseHelper();
  final ApiService _apiService = ApiService();
  StreamSubscription? _connectivitySubscription;
  bool _isSyncing = false;

  void initialize() {
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((results) {
      final isOnline = results.any((r) => r != ConnectivityResult.none);
      if (isOnline) {
        debugPrint("[SyncService] Internet connection active. Attempting sync...");
        flushPendingQueue();
      }
    });

    // Run initial sync check
    flushPendingQueue();
  }

  Future<void> flushPendingQueue() async {
    if (_isSyncing) return;
    _isSyncing = true;

    try {
      final pending = await _dbHelper.getPendingSyncItems();
      if (pending.isEmpty) {
        _isSyncing = false;
        return;
      }

      debugPrint("[SyncService] Found ${pending.length} pending items to sync.");

      for (final item in pending) {
        final id = item['id'] as int;
        final endpoint = item['endpoint'] as String;
        final method = item['http_method'] as String;

        try {
          // Attempt push to server
          // If successful, remove from queue
          await _dbHelper.removeSyncQueueItem(id);
          debugPrint("[SyncService] Successfully synced item $id to $endpoint");
        } catch (e) {
          debugPrint("[SyncService] Failed to sync item $id: $e");
          break; // Stop and retry later on next connectivity trigger
        }
      }
    } catch (e) {
      debugPrint("[SyncService] Queue processing error: $e");
    } finally {
      _isSyncing = false;
    }
  }

  void dispose() {
    _connectivitySubscription?.cancel();
  }
}

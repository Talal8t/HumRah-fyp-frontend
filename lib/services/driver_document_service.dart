import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:fyp/services/protected_api_service.dart';

class DriverDocumentService {
  final ProtectedApiService protectedApi;

  DriverDocumentService({required this.protectedApi});

  // GET ALL DRIVER DOCUMENTS
  Future<List<Map<String, dynamic>>> getMyDocuments() async {
    final response = await protectedApi.get('/api/driver/documents');

    debugPrint('Documents Status: ${response.statusCode}');

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is! List) {
        throw FormatException('Invalid documents response.');
      }

      debugPrint('Documents Count: ${result.length}');

      for (final doc in result) {
        debugPrint(
          'ID: ${doc['documentId']}, '
          'Type: ${doc['documentType']}, '
          'Vehicle: ${doc['vehicleId']}',
        );
      }

      return List<Map<String, dynamic>>.from(result);
    }

    throw Exception('Unable to load documents.');
  }

  // GET SPECIFIC DOCUMENT
  Future<Map<String, dynamic>> getDocumentById(int documentId) async {
    final response = await protectedApi.get(
      '/api/driver/documents/$documentId',
    );

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is Map<String, dynamic> &&
          result['documentId'] == documentId) {
        return result;
      }

      throw FormatException('Invalid document response.');
    }

    if (response.statusCode == 404) {
      throw StateError('Document not found.');
    }

    throw Exception('Unable to load document details.');
  }

  // GET PRIVATE DOCUMENT IMAGE
  Future<Uint8List> getDocumentFile(int documentId) async {
    final response = await protectedApi.get(
      '/api/driver/documents/$documentId/file',
    );

    if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
      return response.bodyBytes;
    }

    if (response.statusCode == 404) {
      throw StateError('Document image not found.');
    }

    throw Exception('Unable to load document image.');
  }

  Future<List<Map<String, dynamic>>> getVehicleDocuments(int vehicleId) async {
    final response = await protectedApi.get(
      '/api/driver/vehicles/$vehicleId/documents',
    );
    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      debugPrint('Vehicle ID: $vehicleId');
      debugPrint('Status: ${response.statusCode}');
      debugPrint('Documents: ${response.body}');

      if (result is! List) {
        throw FormatException('Invalid documents response.');
      }

      return List<Map<String, dynamic>>.from(result);
    }

    throw Exception('Unable to load vehicle documents.');
  }

  Future<void> uploadVehicleDocument({
    required int vehicleId,
    required String documentType,
    required String filePath,
    String? documentNumber,
  }) async {
    // Multipart request ki text fields
    final fields = <String, String>{'documentType': documentType};

    // Registration document ke liye number required hai
    if (documentNumber != null) {
      fields['documentNumber'] = documentNumber;
    }

    final response = await protectedApi.postMultipart(
      '/api/driver/vehicles/$vehicleId/documents',

      fields: fields,

      files: {'file': filePath},
    );

    if (response.statusCode == 200) {
      return;
    }

    String message = 'Unable to upload document.';

    try {
      final result = jsonDecode(response.body);

      if (result is Map<String, dynamic> && result['message'] is String) {
        message = result['message'];
      }
    } catch (_) {
      // Default error message use karo
    }

    if (response.statusCode == 400 ||
        response.statusCode == 401 ||
        response.statusCode == 404 ||
        response.statusCode == 409 ||
        response.statusCode == 413) {
      throw StateError(message);
    }

    throw Exception('Unable to confirm document upload.');
  }
}

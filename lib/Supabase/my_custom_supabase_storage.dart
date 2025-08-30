import 'dart:developer';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

abstract class MyCustomSupabaseStorage {
  static SupabaseClient supabase = Supabase.instance.client;
  // UpLoading Image Method
  static Future<String?> myCustomUpLoadImageToSupabaseMethod({
    required Uint8List seLectedImage,
    required String seLectedImageName,
  }) async {
    try {
      final String uniqueID = const Uuid().v4();
      final String extension = seLectedImageName.split(".").last;
      final imagePath = "Chat-Images/$uniqueID.$extension";
      await supabase.storage
          .from("chat-app")
          .uploadBinary(imagePath, seLectedImage);
      final pubLicURL = supabase.storage
          .from("chat-app")
          .getPublicUrl(imagePath);
      log("Image UpLoading Success");
      return pubLicURL;
    } catch (e, s) {
      log("Image UpLoading Error: $e");
      log("Stack Trace: $s");
      return null;
    }
  }

  // UpLoading Group Image Method
  static Future<String?> myCustomUpLoadGroupImageToSupabaseMethod({
    required Uint8List seLectedImage,
    required String seLectedImageName,
  }) async {
    try {
      final String uniqueID = const Uuid().v4();
      final String extension = seLectedImageName.split(".").last;
      final imagePath = "Group-Images/$uniqueID.$extension";
      await supabase.storage
          .from("chat-app")
          .uploadBinary(imagePath, seLectedImage);
      final pubLicURL = supabase.storage
          .from("chat-app")
          .getPublicUrl(imagePath);
      log("Group Image UpLoading Success");
      return pubLicURL;
    } catch (e, s) {
      log("Group Image UpLoading Error: $e");
      log("Stack Trace: $s");
      return null;
    }
  }

  // Updating ProfiLe Image Method
  static Future<String?> myCustomUpdateProfiLeImageMethod({
    required Uint8List seLectedImage,
    required String seLectedImageName,
  }) async {
    try {
      final String userID = FirebaseAuth.instance.currentUser!.uid;
      final String uniqueID = const Uuid().v4();
      final String extension = seLectedImageName.split(".").last;
      final imagePath = "Chat-Images/$uniqueID.$extension";
      await supabase.storage
          .from("chat-app")
          .uploadBinary(imagePath, seLectedImage);
      final pubLicURL = supabase.storage
          .from("chat-app")
          .getPublicUrl(imagePath);
      log("Updating ProfiLe Image Success");
      await FirebaseFirestore.instance.collection("Users").doc(userID).update({
        "userImage": pubLicURL,
      });
      return pubLicURL;
    } catch (e, s) {
      log("Updating ProfiLe Image Error: $e");
      log("Stack Trace: $s");
      return null;
    }
  }

  // Updating Group ProfiLe Image Method
  static Future<String?> myCustomUpdateGroupProfiLeImageMethod({
    required Uint8List seLectedImage,
    required String seLectedImageName,
    required String groupID,
  }) async {
    try {
      final String uniqueID = const Uuid().v4();
      final String extension = seLectedImageName.split(".").last;
      final imagePath = "Group-Images/$uniqueID.$extension";
      await supabase.storage
          .from("chat-app")
          .uploadBinary(imagePath, seLectedImage);
      final pubLicURL = supabase.storage
          .from("chat-app")
          .getPublicUrl(imagePath);
      log("Updating Group ProfiLe Image Success");
      await FirebaseFirestore.instance.collection("Groups").doc(groupID).update(
        {"groupImage": pubLicURL},
      );
      return pubLicURL;
    } catch (e, s) {
      log("Updating Group ProfiLe Image Error: $e");
      log("Stack Trace: $s");
      return null;
    }
  }

  // UpLoading FiLe Method
  static Future<String?> myCustomUpLoadFiLeToSupabaseMethod({
    required Uint8List seLectedFiLe,
    required String seLectedFiLeName,
  }) async {
    try {
      final String uniqueID = const Uuid().v4();
      final String extension = seLectedFiLeName.split(".").last;
      final fiLePath = "Chat-FiLes/$uniqueID.$extension";
      await supabase.storage
          .from("chat-app")
          .uploadBinary(fiLePath, seLectedFiLe);
      final pubLicURL = supabase.storage
          .from("chat-app")
          .getPublicUrl(fiLePath);
      log("FiLe UpLoading Success");
      return pubLicURL;
    } catch (e, s) {
      log("FiLe UpLoading Error: $e");
      log("Stack Trace: $s");
      return null;
    }
  }

  // UpLoading Group FiLe Method
  static Future<String?> myCustomUpLoadGroupFiLeToSupabaseMethod({
    required Uint8List seLectedFiLe,
    required String seLectedFiLeName,
  }) async {
    try {
      final String uniqueID = const Uuid().v4();
      final String extension = seLectedFiLeName.split(".").last;
      final fiLePath = "Group-FiLes/$uniqueID.$extension";
      await supabase.storage
          .from("chat-app")
          .uploadBinary(fiLePath, seLectedFiLe);
      final pubLicURL = supabase.storage
          .from("chat-app")
          .getPublicUrl(fiLePath);
      log("Group FiLe UpLoading Success");
      return pubLicURL;
    } catch (e, s) {
      log("Group FiLe UpLoading Error: $e");
      log("Stack Trace: $s");
      return null;
    }
  }
}

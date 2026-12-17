import 'dart:async';
import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Helper terpusat untuk menerjemahkan error Supabase & jaringan ke Bahasa Indonesia.
class SupabaseErrorHelper {
  static String parse(Object error) {
    if (error is PostgrestException) {
      return _parsePostgrest(error);
    }
    if (error is AuthException) {
      return _parseAuth(error);
    }
    if (error is SocketException || error is TimeoutException) {
      return 'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.';
    }

    final msg = error.toString().toLowerCase();
    if (msg.contains('socketexception') ||
        msg.contains('failed host lookup') ||
        msg.contains('clientexception') ||
        msg.contains('network') ||
        msg.contains('connection refused')) {
      return 'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.';
    }

    return 'Terjadi kesalahan: $error';
  }

  static String _parsePostgrest(PostgrestException e) {
    if (e.code == '23505') {
      return 'Catatan untuk tanggal ini sudah ada';
    }
    if (e.code == '23514') {
      if (e.message.contains('diastolik_lt_sistolik')) {
        return 'Tekanan diastolik harus lebih kecil dari sistolik';
      }
      return 'Data tidak memenuhi batas validasi yang diizinkan';
    }
    if (e.code == '42501') {
      return 'Akses ditolak oleh kebijakan keamanan (RLS)';
    }
    if (e.code == 'PGRST116') {
      return 'Data tidak ditemukan';
    }
    return 'Kesalahan database: ${e.message}';
  }

  static String _parseAuth(AuthException e) {
    final msg = e.message.toLowerCase();
    if (msg.contains('invalid login credentials')) {
      return 'Email atau password salah';
    }
    if (msg.contains('user already registered')) {
      return 'Email sudah terdaftar. Silakan login.';
    }
    if (msg.contains('email not confirmed')) {
      return 'Email belum dikonfirmasi. Cek inbox email Anda.';
    }
    if (msg.contains('password should be at least')) {
      return 'Password minimal harus 6 karakter';
    }
    if (msg.contains('unable to validate email')) {
      return 'Format email tidak valid';
    }
    return 'Gagal autentikasi: ${e.message}';
  }
}

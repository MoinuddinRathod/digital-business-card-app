import 'package:supabase_flutter/supabase_flutter.dart';

class ImageService {
  static String getImgUrl(String path) {
    final supabase = Supabase.instance.client;
    return supabase.storage.from('images').getPublicUrl(path);
  }
}

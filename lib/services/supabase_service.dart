import 'package:supabase_flutter/supabase_flutter.dart';

/// Global Supabase client accessor.
SupabaseClient get supabase => Supabase.instance.client;

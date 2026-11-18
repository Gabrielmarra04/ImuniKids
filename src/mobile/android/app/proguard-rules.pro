# Regras do R8 (minificação) aplicadas só ao build de release.

# shared_preferences_android (2.5.x) acessa as classes Kotlin do plugin via
# JNI (package:jni). Como o R8 não enxerga esse acesso, ele removia
# SharedPreferencesAsyncApiRegistrar e o app quebrava ao abrir, com
# "NoSuchMethodError ... SharedPreferencesAsyncApiRegistrar" (só em release).
-keep class io.flutter.plugins.sharedpreferences.** { *; }

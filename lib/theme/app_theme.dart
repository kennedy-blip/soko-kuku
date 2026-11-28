// ignore: deprecated_member_use
import 'package:flutter/material.dart';
enum FarmTheme { obsidian, daylight, barn }
class AppTheme {
  static ThemeData data(FarmTheme mode) {
    final dark=mode!=FarmTheme.daylight;
    final bg=mode==FarmTheme.daylight?const Color(0xffeef4ef):const Color(0xff101916);
    final surface=mode==FarmTheme.daylight?Colors.white:const Color(0xff1b2823);
    final primary=mode==FarmTheme.barn?const Color(0xffffd54f):const Color(0xffd8a64c);
    return ThemeData(useMaterial3:true, brightness:dark?Brightness.dark:Brightness.light, scaffoldBackgroundColor:bg, colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xff3c9b70),brightness:dark?Brightness.dark:Brightness.light,primary:primary,surface:surface), cardTheme:CardThemeData(color:surface.withValues(alpha:.88),elevation:0,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20),side:BorderSide(color:primary.withValues(alpha:.18)))), appBarTheme:const AppBarTheme(backgroundColor:Colors.transparent,elevation:0,centerTitle:false));
  }
}

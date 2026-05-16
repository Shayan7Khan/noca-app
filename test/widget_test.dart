import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noca/core/constants/assets.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/ui/custom_widgets/animation/animated_opacity_container.dart';

void main() {
  final log = CustomLogger(className: "Test");
  group('Noca', () {
    //////////////////////////
    test('Should fetch data from the API', () async {
      final res = await http.post(
          Uri.parse("http://159.138.254.112:3002/api/v1/users/signin"),
          body: {"mobile": "+923149095345", "password": "123456789"});

      var decode = jsonDecode(res.body);
      expect(decode['status'], 200);
      expect(decode['body'], null);
    });

    //////////////////////////
    test("should exclude non numeric characters from a string", () {
      ///
      bool isNumeric(String? s) {
        if (s == null) {
          return false;
        }
        return double.tryParse(s) != null;
      }

      ///
      String excludeNonNumericCharacters(String inputString) {
        String outputString = "";
        for (int i = 0; i < inputString.length; i++) {
          if (isNumeric(inputString[i])) {
            outputString += inputString[i];
          }
        }
        return outputString;
      }

      String input = "(303) 343434++ 23";
      String expected = "30334343423";

      log.d("before $input");
      String actual = excludeNonNumericCharacters(input);
      log.d("after $actual");

      expect(actual, expected);
    });
  });

//////////////////////////
  testWidgets('AnimatedOpacityContainer opacity changes over time',
      (WidgetTester tester) async {
    // Build the widget tree
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OpacityAnimatedContainer(
            animationDuration: const Duration(milliseconds: 500),
            opacity: 0.0,
            child: Image.asset(kAppIconImage, height: 73.h, width: 73.w),
          ),
        ),
      ),
    );

    // Verify that the initial opacity is 0.0
    expect(find.byType(Image), findsOneWidget);
    expect(tester.widget<Image>(find.byType(Image)).opacity, 0.0);

    // Wait for 750ms and verify that the opacity is now 1.0
    await tester.pump(const Duration(milliseconds: 750));
    expect(tester.widget<Image>(find.byType(Image)).opacity, 1.0);

    // Wait for 500ms and verify that the opacity is now 0.5
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.widget<Image>(find.byType(Image)).opacity, 0.5);

    // Wait for another 500ms and verify that the opacity is now 0.0
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.widget<Image>(find.byType(Image)).opacity, 0.0);
  });
//////////////////////////
}

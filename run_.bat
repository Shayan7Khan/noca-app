@echo off
echo.
echo ======= Android Section =======
echo 1 run
echo 2 apk
echo 3 app bundle
echo 4 open apk location
echo 5 open android bundle location
echo.
echo ======= iOS Section =======
echo 6 build ios
echo 7 open ios build folder
echo.
echo ======= Anonymous Section =======
echo 8 refresh cache
echo 9 stacked generate
echo 0 for quit
set /p my_option=Choose an option: 

set run=1
set apk=2
set bundle=3
set openFolder=4
set appBundlelocation=5
set iosBuild=6
set ioslocation=7
set refresh=8
set stackeGenerate=9
set quit=0

if "%my_option%"=="%run%" (
    rem dart pub global activate fvm
    rem fvm flutter clean;fvm flutter pub get;
    fvm flutter run
) else if "%my_option%"=="%apk%" (
    rem dart pub global activate fvm
    fvm flutter build apk
) else if "%my_option%"=="%bundle%" (
    rem dart pub global activate fvm
    fvm flutter build appbundle
) else if "%my_option%"=="%openFolder%" (
    start explorer build\app\outputs\flutter-apk\
) else if "%my_option%"=="%refresh%" (
    rem dart pub global activate fvm
    fvm flutter clean
    rem dart pub global activate fvm
    fvm flutter pub get
) else if "%my_option%"=="%stackeGenerate%" (
    stacked generate
) else if "%my_option%"=="%iosBuild%" (
    call build_ios.bat
) else if "%my_option%"=="%ioslocation%" (
    start explorer build\ios\
) else if "%my_option%"=="%appBundlelocation%" (
    start explorer build\app\outputs\bundle\release\
) else if "%my_option%"=="%quit%" (
    echo quit
    cls
) else (
    echo wrong
)

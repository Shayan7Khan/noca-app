@echo off

:: Clean Flutter project
fvm flutter clean
fvm flutter pub cache clean

:: Navigate to ios directory
cd ios

:: Deintegrate and clean CocoaPods
pod deintegrate
del podfile.lock
rd /s /q .symlinks

:: Go back to the root directory
cd ..

:: Activate FVM and get dependencies
dart pub global activate fvm
fvm flutter pub get

:: Navigate to ios directory again
cd ios

:: Install and update CocoaPods
pod install
pod update

:: Go back to the root directory
cd ..

:: Build the iOS app
fvm flutter build ipa

:: Uncomment the following line if you want to run the app
:: fvm flutter run

:: Pause to view any messages
pause

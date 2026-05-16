
#flutter pub cache clean
flutter clean;
cd ios
pod deintegrate
rm podfile.lock
rm -r .symlinks
rm -rf Podfile Podfile.lock Pods
rm -rf ~/Library/Developer/Xcode/DerivedData
cd ..

flutter pub get;

cd ios
pod install
pod update
cd ..

# # fvm flutter build ipa
# fvm flutter run;
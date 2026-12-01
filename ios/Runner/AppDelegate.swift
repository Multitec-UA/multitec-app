import UIKit
import Flutter
import GoogleMaps

@main
@objc class AppDelegate: FlutterAppDelegate {
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        // The key is written into the built Info.plist by scripts/inject_maps_key.sh.
        // It is provided before any map view exists, which happens after launch.
        // No screen draws a map yet, so a build without the key still starts.
        let mapsKey = Bundle.main.object(forInfoDictionaryKey: "GMSApiKey") as? String ?? ""
        if !mapsKey.isEmpty {
            GMSServices.provideAPIKey(mapsKey)
        }
        GeneratedPluginRegistrant.register(with: self)

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
}

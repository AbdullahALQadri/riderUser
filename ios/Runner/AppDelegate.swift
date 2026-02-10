import UIKit
import Flutter
import FirebaseCore
import GoogleMaps
import WebKit
import AVFoundation
import CoreLocation

@main
@objc class AppDelegate: FlutterAppDelegate, CLLocationManagerDelegate {
    var locationManager: CLLocationManager?

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        // Initialize Firebase
        FirebaseApp.configure()

        // Initialize Google Maps SDK
        let apiKey = Bundle.main.object(forInfoDictionaryKey: "API_KEY") as? String ?? ""
        GMSServices.provideAPIKey(apiKey)

        // Register Flutter plugins
        GeneratedPluginRegistrant.register(with: self)

        // Configure WebView for WebRTC (Camera & Microphone)
        configureWebViewPermissions()

        // Setup Flutter MethodChannels
        setupPermissionChannel()
        setupMapsChannel()

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    // ✅ Configure WebView to allow camera/microphone access
    private func configureWebViewPermissions() {
        if #available(iOS 14, *) {
            let webViewConfiguration = WKWebViewConfiguration()
            webViewConfiguration.allowsInlineMediaPlayback = true
            webViewConfiguration.mediaTypesRequiringUserActionForPlayback = []
        }
    }

    // ✅ Setup Flutter MethodChannel for requesting permissions
    private func setupPermissionChannel() {
        let controller = window?.rootViewController as! FlutterViewController
        let permissionChannel = FlutterMethodChannel(name: "permissions", binaryMessenger: controller.binaryMessenger)

        permissionChannel.setMethodCallHandler { (call, result) in
            DispatchQueue.global(qos: .userInitiated).async {
                if call.method == "requestCameraPermission" {
                    self.requestCameraPermission(result: result)
                } else if call.method == "requestMicrophonePermission" {
                    self.requestMicrophonePermission(result: result)
                } else if call.method == "requestLocationPermission" {
                    self.requestLocationPermission(result: result)
                } else {
                    result(FlutterMethodNotImplemented)
                }
            }
        }
    }

    // ✅ Request Camera Permission
    private func requestCameraPermission(result: @escaping FlutterResult) {
        DispatchQueue.main.async {
            AVCaptureDevice.requestAccess(for: .video) { granted in
                result(granted)
            }
        }
    }

    // ✅ Request Microphone Permission
    private func requestMicrophonePermission(result: @escaping FlutterResult) {
        DispatchQueue.main.async {
            AVCaptureDevice.requestAccess(for: .audio) { granted in
                result(granted)
            }
        }
    }

    // ✅ Request Location Permission
    private func requestLocationPermission(result: @escaping FlutterResult) {
        DispatchQueue.main.async {
            self.locationManager = CLLocationManager()
            self.locationManager?.delegate = self
            self.locationManager?.requestWhenInUseAuthorization()
            self.locationManager?.startUpdatingLocation()
            result(true)
        }
    }

    // Handle location authorization status changes
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            print("Location access granted")
        case .denied, .restricted:
            print("Location access denied")
        case .notDetermined:
            print("Waiting for user decision")
        @unknown default:
            print("Unknown location authorization status")
        }
    }

    // Setup Google Maps MethodChannel to provide API key from Info.plist
    private func setupMapsChannel() {
        let controller = window?.rootViewController as! FlutterViewController
        let mapsChannel = FlutterMethodChannel(name: "com.rideon/maps", binaryMessenger: controller.binaryMessenger)

        mapsChannel.setMethodCallHandler { (call, result) in
            if call.method == "getGoogleMapsApiKey" {
                let key = Bundle.main.object(forInfoDictionaryKey: "API_KEY") as? String ?? ""
                result(key)
            } else {
                result(FlutterMethodNotImplemented)
            }
        }
    }
}

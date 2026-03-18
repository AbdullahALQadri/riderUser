import UIKit
import Flutter
import FirebaseCore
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

        // Register Flutter plugins
        GeneratedPluginRegistrant.register(with: self)

        // Configure WebView for WebRTC (Camera & Microphone)
        configureWebViewPermissions()

        // Setup Flutter MethodChannels
        setupPermissionChannel()

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    private func configureWebViewPermissions() {
        if #available(iOS 14, *) {
            let webViewConfiguration = WKWebViewConfiguration()
            webViewConfiguration.allowsInlineMediaPlayback = true
            webViewConfiguration.mediaTypesRequiringUserActionForPlayback = []
        }
    }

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

    private func requestCameraPermission(result: @escaping FlutterResult) {
        DispatchQueue.main.async {
            AVCaptureDevice.requestAccess(for: .video) { granted in
                result(granted)
            }
        }
    }

    private func requestMicrophonePermission(result: @escaping FlutterResult) {
        DispatchQueue.main.async {
            AVCaptureDevice.requestAccess(for: .audio) { granted in
                result(granted)
            }
        }
    }

    private func requestLocationPermission(result: @escaping FlutterResult) {
        DispatchQueue.main.async {
            self.locationManager = CLLocationManager()
            self.locationManager?.delegate = self
            self.locationManager?.requestWhenInUseAuthorization()
            self.locationManager?.startUpdatingLocation()
            result(true)
        }
    }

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
}

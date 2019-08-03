import UIKit
import MapKit
import CoreLocation

final class ObjectAnnotation: NSObject, MKAnnotation {
    let object: CultureObject
    var coordinate: CLLocationCoordinate2D
    var title: String?
    var subtitle: String?

    init(object: CultureObject) {
        self.object = object
        coordinate = CLLocationCoordinate2D(latitude: object.lat, longitude: object.lon)
        title = object.title
        subtitle = object.yearLost.map { "lost in \($0)" }
        super.init()
    }
}

final class MapViewController: UIViewController, MKMapViewDelegate, CLLocationManagerDelegate {
    private let mapView = MKMapView()
    private let locationManager = CLLocationManager()
    private var routeOverlay: MKPolyline?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Culture"
        mapView.frame = view.bounds
        mapView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        mapView.delegate = self
        mapView.showsUserLocation = true
        view.addSubview(mapView)
        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .refresh, target: self, action: #selector(load))
        load()
    }

    @objc private func load() {
        ApiClient.shared.objects { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let objects):
                self.mapView.removeAnnotations(self.mapView.annotations.filter { $0 is ObjectAnnotation })
                self.mapView.addAnnotations(objects.map { ObjectAnnotation(object: $0) })
                self.mapView.showAnnotations(self.mapView.annotations.filter { $0 is ObjectAnnotation }, animated: true)
            case .failure(let error):
                self.showError(error)
            }
        }
    }

    private func showError(_ error: Error) {
        let alert = UIAlertController(title: "Error", message: error.localizedDescription, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        guard annotation is ObjectAnnotation else { return nil }
        let id = "object"
        let view = (mapView.dequeueReusableAnnotationView(withIdentifier: id) as? MKMarkerAnnotationView)
            ?? MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: id)
        view.annotation = annotation
        view.canShowCallout = true
        view.markerTintColor = .red
        let routeButton = UIButton(type: .system)
        routeButton.setTitle("Route", for: .normal)
        routeButton.sizeToFit()
        view.rightCalloutAccessoryView = routeButton
        let arButton = UIButton(type: .system)
        arButton.setTitle("AR", for: .normal)
        arButton.sizeToFit()
        view.leftCalloutAccessoryView = arButton
        return view
    }

    func mapView(_ mapView: MKMapView, annotationView view: MKAnnotationView, calloutAccessoryControlTapped control: UIControl) {
        guard let annotation = view.annotation as? ObjectAnnotation else { return }
        if control === view.leftCalloutAccessoryView {
            navigationController?.pushViewController(ARViewController(object: annotation.object), animated: true)
        } else {
            showRoute(to: annotation)
        }
    }

    private func showRoute(to annotation: ObjectAnnotation) {
        let request = MKDirections.Request()
        request.source = MKMapItem.forCurrentLocation()
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: annotation.coordinate))
        request.transportType = .walking
        MKDirections(request: request).calculate { [weak self] response, error in
            guard let self = self else { return }
            guard let route = response?.routes.first else {
                self.showError(error ?? ApiError.noData)
                return
            }
            if let old = self.routeOverlay {
                self.mapView.removeOverlay(old)
            }
            self.routeOverlay = route.polyline
            self.mapView.addOverlay(route.polyline)
            self.mapView.setVisibleMapRect(route.polyline.boundingMapRect,
                                           edgePadding: UIEdgeInsets(top: 80, left: 40, bottom: 80, right: 40),
                                           animated: true)
        }
    }

    func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
        let renderer = MKPolylineRenderer(overlay: overlay)
        renderer.strokeColor = .blue
        renderer.lineWidth = 5
        return renderer
    }
}

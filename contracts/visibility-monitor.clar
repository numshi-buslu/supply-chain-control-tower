
(define-data-var shipment-id-counter uint u0)
(define-data-var alert-id-counter uint u0)
(define-data-var active-exceptions uint u0)

(define-map shipments
  { shipment-id: uint }
  { origin: (string-ascii 50), destination: (string-ascii 50), status: (string-ascii 20), carrier: principal }
)

(define-map shipment-events
  { event-id: uint }
  { shipment-id: uint, event-type: (string-ascii 30), location: (string-ascii 50), timestamp: uint }
)

(define-map exceptions
  { exception-id: uint }
  { shipment-id: uint, exception-type: (string-ascii 50), severity: uint, resolved: bool }
)

(define-map predictive-alerts
  { alert-id: uint }
  { shipment-id: uint, prediction: (string-ascii 100), confidence: uint }
)

(define-map decision-support
  { decision-id: uint }
  { shipment-id: uint, recommendation: (string-ascii 150), impact-score: uint }
)

(define-public (create-shipment (origin (string-ascii 50)) (destination (string-ascii 50)) (carrier principal))
  (let ((ship-id (var-get shipment-id-counter)))
    (map-set shipments { shipment-id: ship-id }
      { origin: origin, destination: destination, status: "in-transit", carrier: carrier }
    )
    (var-set shipment-id-counter (+ ship-id u1))
    (ok ship-id)
  )
)

(define-public (update-shipment-status (shipment-id uint) (new-status (string-ascii 20)))
  (match (map-get? shipments { shipment-id: shipment-id })
    shipment
      (begin
        (map-set shipments { shipment-id: shipment-id }
          (merge shipment { status: new-status })
        )
        (ok true)
      )
    (err u1)
  )
)

(define-public (log-shipment-event (shipment-id uint) (event-type (string-ascii 30)) (location (string-ascii 50)) (timestamp uint))
  (let ((event-id (var-get shipment-id-counter)))
    (map-set shipment-events { event-id: event-id }
      { shipment-id: shipment-id, event-type: event-type, location: location, timestamp: timestamp }
    )
    (var-set shipment-id-counter (+ event-id u1))
    (ok event-id)
  )
)

(define-public (report-exception (shipment-id uint) (exception-type (string-ascii 50)) (severity uint))
  (if (<= severity u10)
    (let ((exc-id (var-get alert-id-counter)))
      (map-set exceptions { exception-id: exc-id }
        { shipment-id: shipment-id, exception-type: exception-type, severity: severity, resolved: false }
      )
      (var-set active-exceptions (+ (var-get active-exceptions) u1))
      (var-set alert-id-counter (+ exc-id u1))
      (ok exc-id)
    )
    (err u2)
  )
)

(define-public (resolve-exception (exception-id uint))
  (match (map-get? exceptions { exception-id: exception-id })
    exception
      (begin
        (map-set exceptions { exception-id: exception-id }
          (merge exception { resolved: true })
        )
        (var-set active-exceptions (- (var-get active-exceptions) u1))
        (ok true)
      )
    (err u3)
  )
)

(define-public (create-predictive-alert (shipment-id uint) (prediction (string-ascii 100)) (confidence uint))
  (if (<= confidence u100)
    (let ((alert-id (var-get alert-id-counter)))
      (map-set predictive-alerts { alert-id: alert-id }
        { shipment-id: shipment-id, prediction: prediction, confidence: confidence }
      )
      (var-set alert-id-counter (+ alert-id u1))
      (ok alert-id)
    )
    (err u4)
  )
)

(define-public (generate-recommendation (shipment-id uint) (recommendation (string-ascii 150)) (impact-score uint))
  (if (<= impact-score u100)
    (let ((decision-id (var-get alert-id-counter)))
      (map-set decision-support { decision-id: decision-id }
        { shipment-id: shipment-id, recommendation: recommendation, impact-score: impact-score }
      )
      (var-set alert-id-counter (+ decision-id u1))
      (ok decision-id)
    )
    (err u5)
  )
)

(define-read-only (get-shipment (shipment-id uint))
  (map-get? shipments { shipment-id: shipment-id })
)

(define-read-only (get-shipment-event (event-id uint))
  (map-get? shipment-events { event-id: event-id })
)

(define-read-only (get-exception (exception-id uint))
  (map-get? exceptions { exception-id: exception-id })
)

(define-read-only (get-predictive-alert (alert-id uint))
  (map-get? predictive-alerts { alert-id: alert-id })
)

(define-read-only (get-recommendation (decision-id uint))
  (map-get? decision-support { decision-id: decision-id })
)

(define-read-only (active-exception-count)
  (var-get active-exceptions)
)


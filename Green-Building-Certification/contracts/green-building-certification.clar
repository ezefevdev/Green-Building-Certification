;; Green Building Certification Smart Contract
;; Blockchain-verified sustainable construction practices

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-BUILDING-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-CERTIFIED (err u102))
(define-constant ERR-INVALID-SCORE (err u103))
(define-constant ERR-CERTIFICATION-EXPIRED (err u104))
(define-constant ERR-INSUFFICIENT-SCORE (err u105))
(define-constant ERR-AUDITOR-NOT-FOUND (err u106))
(define-constant ERR-ALREADY-EXISTS (err u107))

;; Data Variables
(define-data-var contract-owner principal CONTRACT-OWNER)
(define-data-var certification-fee uint u1000000) ;; 1 STX in microSTX
(define-data-var minimum-score uint u70) ;; Minimum score for certification (out of 100)

;; Data Maps
(define-map buildings
  { building-id: uint }
  {
    owner: principal,
    address: (string-ascii 200),
    building-type: (string-ascii 50),
    construction-date: uint,
    total-area: uint,
    status: (string-ascii 20)
  }
)

(define-map certifications
  { building-id: uint }
  {
    certification-level: (string-ascii 20),
    score: uint,
    certified-by: principal,
    issue-date: uint,
    expiry-date: uint,
    energy-efficiency: uint,
    water-conservation: uint,
    material-sustainability: uint,
    waste-management: uint,
    indoor-air-quality: uint,
    is-active: bool
  }
)

(define-map authorized-auditors
  { auditor: principal }
  {
    name: (string-ascii 100),
    license-number: (string-ascii 50),
    specialization: (string-ascii 100),
    is-active: bool,
    certifications-issued: uint
  }
)

(define-map audit-reports
  { building-id: uint, audit-id: uint }
  {
    auditor: principal,
    audit-date: uint,
    energy-score: uint,
    water-score: uint,
    materials-score: uint,
    waste-score: uint,
    air-quality-score: uint,
    overall-score: uint,
    report-hash: (buff 32),
    status: (string-ascii 20)
  }
)

;; Data Variables for counters
(define-data-var building-counter uint u0)
(define-data-var audit-counter uint u0)

;; Public Functions

;; Register a new building
(define-public (register-building (address (string-ascii 200)) 
                                 (building-type (string-ascii 50))
                                 (construction-date uint)
                                 (total-area uint))
  (let
    (
      (building-id (+ (var-get building-counter) u1))
    )
    (asserts! (> (len address) u0) (err u108))
    (asserts! (> total-area u0) (err u109))
    
    (map-set buildings
      { building-id: building-id }
      {
        owner: tx-sender,
        address: address,
        building-type: building-type,
        construction-date: construction-date,
        total-area: total-area,
        status: "registered"
      }
    )
    (var-set building-counter building-id)
    (ok building-id)
  )
)

;; Add authorized auditor (only contract owner)
(define-public (add-auditor (auditor principal)
                           (name (string-ascii 100))
                           (license-number (string-ascii 50))
                           (specialization (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (map-get? authorized-auditors { auditor: auditor })) ERR-ALREADY-EXISTS)
    
    (map-set authorized-auditors
      { auditor: auditor }
      {
        name: name,
        license-number: license-number,
        specialization: specialization,
        is-active: true,
        certifications-issued: u0
      }
    )
    (ok true)
  )
)

;; Submit audit report (only authorized auditors)
(define-public (submit-audit-report (building-id uint)
                                   (energy-score uint)
                                   (water-score uint)
                                   (materials-score uint)
                                   (waste-score uint)
                                   (air-quality-score uint)
                                   (report-hash (buff 32)))
  (let
    (
      (audit-id (+ (var-get audit-counter) u1))
      (auditor-data (unwrap! (map-get? authorized-auditors { auditor: tx-sender }) ERR-AUDITOR-NOT-FOUND))
      (building-data (unwrap! (map-get? buildings { building-id: building-id }) ERR-BUILDING-NOT-FOUND))
      (overall-score (/ (+ energy-score water-score materials-score waste-score air-quality-score) u5))
    )
    
    (asserts! (get is-active auditor-data) ERR-NOT-AUTHORIZED)
    (asserts! (and (<= energy-score u100) (<= water-score u100) (<= materials-score u100) 
                   (<= waste-score u100) (<= air-quality-score u100)) ERR-INVALID-SCORE)
    
    (map-set audit-reports
      { building-id: building-id, audit-id: audit-id }
      {
        auditor: tx-sender,
        audit-date: block-height,
        energy-score: energy-score,
        water-score: water-score,
        materials-score: materials-score,
        waste-score: waste-score,
        air-quality-score: air-quality-score,
        overall-score: overall-score,
        report-hash: report-hash,
        status: "completed"
      }
    )
    
    (var-set audit-counter audit-id)
    (ok audit-id)
  )
)

;; Issue certification based on audit report
(define-public (issue-certification (building-id uint) (audit-id uint))
  (let
    (
      (audit-data (unwrap! (map-get? audit-reports { building-id: building-id, audit-id: audit-id }) ERR-BUILDING-NOT-FOUND))
      (auditor-data (unwrap! (map-get? authorized-auditors { auditor: (get auditor audit-data) }) ERR-AUDITOR-NOT-FOUND))
      (building-data (unwrap! (map-get? buildings { building-id: building-id }) ERR-BUILDING-NOT-FOUND))
      (overall-score (get overall-score audit-data))
      (certification-level (get-certification-level overall-score))
      (expiry-date (+ block-height u52560)) ;; Approximately 1 year in blocks
    )
    
    (asserts! (is-eq tx-sender (get auditor audit-data)) ERR-NOT-AUTHORIZED)
    (asserts! (>= overall-score (var-get minimum-score)) ERR-INSUFFICIENT-SCORE)
    
    (map-set certifications
      { building-id: building-id }
      {
        certification-level: certification-level,
        score: overall-score,
        certified-by: tx-sender,
        issue-date: block-height,
        expiry-date: expiry-date,
        energy-efficiency: (get energy-score audit-data),
        water-conservation: (get water-score audit-data),
        material-sustainability: (get materials-score audit-data),
        waste-management: (get waste-score audit-data),
        indoor-air-quality: (get air-quality-score audit-data),
        is-active: true
      }
    )
    
    ;; Update auditor's certification count
    (map-set authorized-auditors
      { auditor: tx-sender }
      (merge auditor-data { certifications-issued: (+ (get certifications-issued auditor-data) u1) })
    )
    
    ;; Update building status
    (map-set buildings
      { building-id: building-id }
      (merge building-data { status: "certified" })
    )
    
    (ok true)
  )
)

;; Renew certification
(define-public (renew-certification (building-id uint) (new-audit-id uint))
  (let
    (
      (current-cert (unwrap! (map-get? certifications { building-id: building-id }) ERR-BUILDING-NOT-FOUND))
      (audit-data (unwrap! (map-get? audit-reports { building-id: building-id, audit-id: new-audit-id }) ERR-BUILDING-NOT-FOUND))
      (overall-score (get overall-score audit-data))
      (certification-level (get-certification-level overall-score))
      (new-expiry-date (+ block-height u52560))
    )
    
    (asserts! (is-eq tx-sender (get auditor audit-data)) ERR-NOT-AUTHORIZED)
    (asserts! (>= overall-score (var-get minimum-score)) ERR-INSUFFICIENT-SCORE)
    
    (map-set certifications
      { building-id: building-id }
      {
        certification-level: certification-level,
        score: overall-score,
        certified-by: tx-sender,
        issue-date: block-height,
        expiry-date: new-expiry-date,
        energy-efficiency: (get energy-score audit-data),
        water-conservation: (get water-score audit-data),
        material-sustainability: (get materials-score audit-data),
        waste-management: (get waste-score audit-data),
        indoor-air-quality: (get air-quality-score audit-data),
        is-active: true
      }
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get building information
(define-read-only (get-building (building-id uint))
  (map-get? buildings { building-id: building-id })
)

;; Get certification information
(define-read-only (get-certification (building-id uint))
  (map-get? certifications { building-id: building-id })
)

;; Get audit report
(define-read-only (get-audit-report (building-id uint) (audit-id uint))
  (map-get? audit-reports { building-id: building-id, audit-id: audit-id })
)

;; Get auditor information
(define-read-only (get-auditor (auditor principal))
  (map-get? authorized-auditors { auditor: auditor })
)

;; Check if certification is valid
(define-read-only (is-certification-valid (building-id uint))
  (match (map-get? certifications { building-id: building-id })
    cert-data (and (get is-active cert-data) 
                   (> (get expiry-date cert-data) block-height))
    false
  )
)

;; Get certification level based on score
(define-read-only (get-certification-level (score uint))
  (if (>= score u90)
    "PLATINUM"
    (if (>= score u80)
      "GOLD"
      (if (>= score u70)
        "SILVER"
        "BRONZE"
      )
    )
  )
)

;; Get current counters
(define-read-only (get-building-counter)
  (var-get building-counter)
)

(define-read-only (get-audit-counter)
  (var-get audit-counter)
)
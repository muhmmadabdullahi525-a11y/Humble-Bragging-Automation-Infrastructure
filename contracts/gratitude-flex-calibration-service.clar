;; Gratitude Flex Calibration Service
;; Balances thankfulness with subtle superiority for optimal engagement rates

;; Contract owner
(define-data-var contract-owner principal tx-sender)

;; Data structures for calibration profiles
(define-map calibration-profiles uint {
    user: principal,
    gratitude-level: uint,
    flex-intensity: uint,
    engagement-target: uint,
    audience-type: (string-ascii 20),
    platform-settings: {
        linkedin-modifier: uint,
        twitter-modifier: uint,
        instagram-modifier: uint
    },
    performance-metrics: {
        avg-likes: uint,
        avg-comments: uint,
        backlash-incidents: uint
    },
    last-calibrated: uint
})

;; Counter for profile IDs
(define-data-var profile-counter uint u0)

;; Gratitude phrase templates with different intensity levels
(define-constant gratitude-phrases-low (list
    u"thankful for this opportunity"
    u"grateful for the support"
    u"appreciate everyone who helped"
    u"blessed to be here"
    u"feeling fortunate today"
))

(define-constant gratitude-phrases-medium (list
    u"incredibly grateful and humbled"
    u"overwhelmed by the love and support"
    u"can't believe how blessed I am"
    u"beyond thankful for this journey"
    u"grateful tears are flowing"
))

(define-constant gratitude-phrases-high (list
    u"words cannot express my gratitude"
    u"literally crying tears of joy and gratitude"
    u"so humbled I don't deserve this"
    u"grateful beyond human comprehension"
    u"universe conspired to bless me"
))

;; Flex elements with different subtlety levels
(define-constant subtle-flexes (list
    u"little update on my journey"
    u"small win to share"
    u"modest milestone reached"
    u"tiny step forward"
    u"minor achievement unlocked"
))

(define-constant medium-flexes (list
    u"exciting news to share"
    u"thrilled to announce"
    u"proud moment to celebrate"
    u"significant milestone achieved"
    u"major breakthrough happened"
))

(define-constant bold-flexes (list
    u"incredible announcement"
    u"life-changing achievement"
    u"historic milestone reached"
    u"unprecedented success story"
    u"legendary accomplishment"
))

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROFILE-NOT-FOUND (err u101))
(define-constant ERR-INVALID-PARAMETERS (err u102))
(define-constant ERR-CALIBRATION-FAILED (err u103))

;; Platform modifier constants
(define-constant LINKEDIN-BASE u100)
(define-constant TWITTER-BASE u80)
(define-constant INSTAGRAM-BASE u120)

;; Calculate optimal gratitude-to-flex ratio
(define-private (calculate-optimal-ratio (audience-type (string-ascii 20)) (engagement-target uint))
    (if (is-eq audience-type "professional")
        ;; Professional audience: higher gratitude, lower flex
        (if (> engagement-target u80)
            { gratitude: u75, flex: u25 }
            { gratitude: u85, flex: u15 })
        ;; General audience: more balanced approach
        (if (> engagement-target u60)
            { gratitude: u60, flex: u40 }
            { gratitude: u70, flex: u30 })
    )
)

;; Create new calibration profile
(define-public (create-profile
    (gratitude-level uint)
    (flex-intensity uint)
    (engagement-target uint)
    (audience-type (string-ascii 20)))
    (let (
        (profile-id (+ (var-get profile-counter) u1))
        (optimal-ratio (calculate-optimal-ratio audience-type engagement-target))
    )
        (begin
            (asserts! (and (<= gratitude-level u100) (<= flex-intensity u100) (<= engagement-target u100)) ERR-INVALID-PARAMETERS)
            (var-set profile-counter profile-id)
            (map-set calibration-profiles profile-id {
                user: tx-sender,
                gratitude-level: gratitude-level,
                flex-intensity: flex-intensity,
                engagement-target: engagement-target,
                audience-type: audience-type,
                platform-settings: {
                    linkedin-modifier: LINKEDIN-BASE,
                    twitter-modifier: TWITTER-BASE,
                    instagram-modifier: INSTAGRAM-BASE
                },
                performance-metrics: {
                    avg-likes: u0,
                    avg-comments: u0,
                    backlash-incidents: u0
                },
                last-calibrated: stacks-block-height
            })
            (ok profile-id)
        )
    )
)

;; Update performance metrics and recalibrate
(define-public (update-metrics
    (profile-id uint)
    (likes uint)
    (comments uint)
    (backlash-count uint))
    (let (
        (profile (unwrap! (map-get? calibration-profiles profile-id) ERR-PROFILE-NOT-FOUND))
    )
        (if (is-eq tx-sender (get user profile))
            (let (
                (current-metrics (get performance-metrics profile))
                (new-avg-likes (/ (+ (get avg-likes current-metrics) likes) u2))
                (new-avg-comments (/ (+ (get avg-comments current-metrics) comments) u2))
                (total-backlash (+ (get backlash-incidents current-metrics) backlash-count))
                (recalibrated-profile (recalibrate-profile profile new-avg-likes new-avg-comments total-backlash))
            )
                (map-set calibration-profiles profile-id recalibrated-profile)
                (ok profile-id)
            )
            ERR-NOT-AUTHORIZED
        )
    )
)

;; Recalibrate profile based on performance metrics
(define-private (recalibrate-profile (profile (tuple (user principal) (gratitude-level uint) (flex-intensity uint) (engagement-target uint) (audience-type (string-ascii 20)) (platform-settings (tuple (linkedin-modifier uint) (twitter-modifier uint) (instagram-modifier uint))) (performance-metrics (tuple (avg-likes uint) (avg-comments uint) (backlash-incidents uint))) (last-calibrated uint))) (avg-likes uint) (avg-comments uint) (backlash-incidents uint))
    (let (
        (current-gratitude (get gratitude-level profile))
        (current-flex (get flex-intensity profile))
        (engagement-score (+ avg-likes (* avg-comments u3)))
        (backlash-penalty (* backlash-incidents u10))
        ;; Adjust based on performance
        (new-gratitude (if (> backlash-incidents u2)
                          (if (< (+ current-gratitude u10) u100)
                              (+ current-gratitude u10)
                              u100)
                          current-gratitude))
        (new-flex (if (< engagement-score (get engagement-target profile))
                     (if (< (+ current-flex u5) u100)
                         (+ current-flex u5)
                         u100)
                     (if (> backlash-incidents u1)
                         (if (> (- current-flex u8) u10)
                             (- current-flex u8)
                             u10)
                         current-flex)))
    )
        (merge profile {
            gratitude-level: new-gratitude,
            flex-intensity: new-flex,
            performance-metrics: {
                avg-likes: avg-likes,
                avg-comments: avg-comments,
                backlash-incidents: backlash-incidents
            },
            last-calibrated: stacks-block-height
        })
    )
)

;; Generate optimized post content
(define-public (generate-optimized-post
    (profile-id uint)
    (achievement (string-utf8 300))
    (platform (string-ascii 10)))
    (let (
        (profile (unwrap! (map-get? calibration-profiles profile-id) ERR-PROFILE-NOT-FOUND))
    )
        (if (is-eq tx-sender (get user profile))
            (let (
                (gratitude-phrase (select-gratitude-phrase (get gratitude-level profile)))
                (flex-element (select-flex-element (get flex-intensity profile)))
                (platform-modifier (get-platform-modifier profile platform))
            )
                (ok (construct-post gratitude-phrase flex-element achievement platform-modifier))
            )
            ERR-NOT-AUTHORIZED
        )
    )
)

;; Select appropriate gratitude phrase based on level
(define-private (select-gratitude-phrase (level uint))
    (if (<= level u30)
        (default-to u"thankful for this opportunity" (element-at gratitude-phrases-low (mod stacks-block-height u5)))
        (if (<= level u70)
            (default-to u"incredibly grateful and humbled" (element-at gratitude-phrases-medium (mod stacks-block-height u5)))
            (default-to u"words cannot express my gratitude" (element-at gratitude-phrases-high (mod stacks-block-height u5)))
        )
    )
)

;; Select appropriate flex element based on intensity
(define-private (select-flex-element (intensity uint))
    (if (<= intensity u30)
        (default-to u"little update on my journey" (element-at subtle-flexes (mod stacks-block-height u5)))
        (if (<= intensity u70)
            (default-to u"exciting news to share" (element-at medium-flexes (mod stacks-block-height u5)))
            (default-to u"incredible announcement" (element-at bold-flexes (mod stacks-block-height u5)))
        )
    )
)

;; Get platform-specific modifier
(define-private (get-platform-modifier (profile (tuple (user principal) (gratitude-level uint) (flex-intensity uint) (engagement-target uint) (audience-type (string-ascii 20)) (platform-settings (tuple (linkedin-modifier uint) (twitter-modifier uint) (instagram-modifier uint))) (performance-metrics (tuple (avg-likes uint) (avg-comments uint) (backlash-incidents uint))) (last-calibrated uint))) (platform (string-ascii 10)))
    (let (
        (settings (get platform-settings profile))
    )
        (if (is-eq platform "linkedin")
            (get linkedin-modifier settings)
            (if (is-eq platform "twitter")
                (get twitter-modifier settings)
                (get instagram-modifier settings)
            )
        )
    )
)

;; Construct the final post
(define-private (construct-post (gratitude (string-utf8 200)) (flex (string-utf8 200)) (achievement (string-utf8 300)) (modifier uint))
    (concat 
        (concat flex u": ")
        (concat 
            (concat achievement u". ")
            (concat gratitude u" for everyone who made this possible!"))))

;; Get profile by ID
(define-read-only (get-profile (profile-id uint))
    (map-get? calibration-profiles profile-id))

;; Get user's profiles
(define-read-only (get-user-profiles (user principal))
    (let (
        (current-id (var-get profile-counter))
    )
        (filter-profiles-by-user user current-id)
    )
)

;; Helper to filter profiles by user
(define-private (filter-profiles-by-user (user principal) (max-id uint))
    (map get-profile-if-user-matches 
         (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10)))

;; Helper to get profile if user matches
(define-private (get-profile-if-user-matches (id uint))
    (match (map-get? calibration-profiles id)
        profile (if (is-eq (get user profile) tx-sender)
                   (some profile)
                   none)
        none))

;; Get calibration recommendations
(define-read-only (get-recommendations (profile-id uint))
    (match (map-get? calibration-profiles profile-id)
        profile (let (
            (metrics (get performance-metrics profile))
            (backlash-count (get backlash-incidents metrics))
            (engagement (+ (get avg-likes metrics) (* (get avg-comments metrics) u3)))
        )
            (ok {
                recommended-gratitude: (if (> backlash-count u2) u85 u70),
                recommended-flex: (if (< engagement (get engagement-target profile)) u40 u25),
                risk-level: (if (> backlash-count u3) "high" "low"),
                next-calibration: (+ (get last-calibrated profile) u144) ;; ~1 day in blocks
            })
        )
        ERR-PROFILE-NOT-FOUND
    )
)

;; Get total profiles created
(define-read-only (get-total-profiles)
    (var-get profile-counter))

;; Contract owner functions
(define-public (set-contract-owner (new-owner principal))
    (if (is-eq tx-sender (var-get contract-owner))
        (begin
            (var-set contract-owner new-owner)
            (ok true)
        )
        ERR-NOT-AUTHORIZED
    )
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (var-get contract-owner))

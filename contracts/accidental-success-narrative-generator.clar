;; Accidental Success Narrative Generator
;; Converts deliberate career moves into serendipitous journey storytelling

;; Contract owner
(define-data-var contract-owner principal tx-sender)

;; Data structures for narrative elements
(define-map narratives uint {
    original-achievement: (string-utf8 500),
    accidental-narrative: (string-utf8 1000),
    struggle-elements: (list 5 (string-utf8 200)),
    coincidence-factors: (list 3 (string-utf8 150)),
    humility-score: uint,
    authenticity-rating: uint,
    creator: principal,
    timestamp: uint
})

;; Counter for narrative IDs
(define-data-var narrative-counter uint u0)

;; Predefined struggle elements for authentic storytelling
(define-constant struggle-library (list
    u"almost gave up multiple times"
    u"imposter syndrome was real"
    u"countless rejections before this"
    u"working nights and weekends"
    u"learning everything from scratch"
    u"networking felt awkward at first"
    u"doubted myself constantly"
    u"financial stress was overwhelming"
    u"family thought I was crazy"
    u"took years longer than expected"
))

;; Predefined coincidence factors
(define-constant coincidence-library (list
    u"happened to meet someone at coffee shop"
    u"random LinkedIn message changed everything"
    u"overheard conversation in elevator"
    u"accidentally applied to wrong position"
    u"stuck in traffic led to revelation"
    u"missed original opportunity, found better one"
    u"typo in email created new connection"
    u"cancelled meeting opened new door"
    u"late to interview, perfect timing"
    u"wrong turn led to right place"
))

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-NARRATIVE (err u101))
(define-constant ERR-NARRATIVE-NOT-FOUND (err u102))
(define-constant ERR-INVALID-PARAMETERS (err u103))

;; Utility function to get current block height as timestamp
(define-private (get-timestamp)
    stacks-block-height)

;; Calculate humility score based on narrative elements
(define-private (calculate-humility-score (struggle-count uint) (gratitude-mentions uint))
    (+ (* struggle-count u20) (* gratitude-mentions u15)))

;; Calculate authenticity rating based on various factors
(define-private (calculate-authenticity (coincidence-count uint) (specific-details uint))
    (if (and (>= coincidence-count u1) (<= coincidence-count u3))
        (+ u60 (* specific-details u10))
        u40))

;; Create a new accidental success narrative
(define-public (create-narrative
    (achievement (string-utf8 500))
    (struggle-elements (list 5 (string-utf8 200)))
    (coincidence-factors (list 3 (string-utf8 150))))
    (let (
        (narrative-id (+ (var-get narrative-counter) u1))
        (narrative-text (generate-narrative achievement struggle-elements coincidence-factors))
        (humility (calculate-humility-score (len struggle-elements) u3))
        (authenticity (calculate-authenticity (len coincidence-factors) u5))
    )
        (begin
            (var-set narrative-counter narrative-id)
            (map-set narratives narrative-id {
                original-achievement: achievement,
                accidental-narrative: narrative-text,
                struggle-elements: struggle-elements,
                coincidence-factors: coincidence-factors,
                humility-score: humility,
                authenticity-rating: authenticity,
                creator: tx-sender,
                timestamp: (get-timestamp)
            })
            (ok narrative-id)
        )
    )
)

;; Generate the narrative text combining achievement with accidental elements
(define-private (generate-narrative
    (achievement (string-utf8 500))
    (struggles (list 5 (string-utf8 200)))
    (coincidences (list 3 (string-utf8 150))))
    (concat 
        (concat u"So this is awkward to share, but I somehow landed " achievement)
        (concat 
            (concat u". Honestly, I " (default-to u"struggled more than expected" (element-at struggles u0)))
            (concat 
                (concat u" and it felt like pure luck when " (default-to u"things just aligned perfectly" (element-at coincidences u0)))
                u". Still processing that this actually happened!")))
)

;; Get narrative by ID
(define-read-only (get-narrative (narrative-id uint))
    (map-get? narratives narrative-id))

;; Get narratives by creator
(define-read-only (get-narratives-by-creator (creator principal))
    (let (
        (current-id (var-get narrative-counter))
    )
        (filter-narratives-by-creator creator current-id)
    )
)

;; Helper function to filter narratives by creator
(define-private (filter-narratives-by-creator (creator principal) (max-id uint))
    (map get-narrative-if-creator-matches 
         (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10)))

;; Helper to get narrative if creator matches
(define-private (get-narrative-if-creator-matches (id uint))
    (match (map-get? narratives id)
        narrative (if (is-eq (get creator narrative) tx-sender)
                     (some narrative)
                     none)
        none))

;; Update narrative (only by creator)
(define-public (update-narrative
    (narrative-id uint)
    (new-achievement (string-utf8 500))
    (new-struggles (list 5 (string-utf8 200)))
    (new-coincidences (list 3 (string-utf8 150))))
    (let (
        (existing-narrative (unwrap! (map-get? narratives narrative-id) ERR-NARRATIVE-NOT-FOUND))
    )
        (if (is-eq tx-sender (get creator existing-narrative))
            (let (
                (new-narrative-text (generate-narrative new-achievement new-struggles new-coincidences))
                (new-humility (calculate-humility-score (len new-struggles) u3))
                (new-authenticity (calculate-authenticity (len new-coincidences) u5))
            )
                (map-set narratives narrative-id
                    (merge existing-narrative {
                        original-achievement: new-achievement,
                        accidental-narrative: new-narrative-text,
                        struggle-elements: new-struggles,
                        coincidence-factors: new-coincidences,
                        humility-score: new-humility,
                        authenticity-rating: new-authenticity
                    })
                )
                (ok narrative-id)
            )
            ERR-NOT-AUTHORIZED
        )
    )
)

;; Get random struggle element (simplified randomness using block height)
(define-read-only (get-random-struggle)
    (let (
        (random-index (mod stacks-block-height (len struggle-library)))
    )
        (element-at struggle-library random-index)
    )
)

;; Get random coincidence factor
(define-read-only (get-random-coincidence)
    (let (
        (random-index (mod (+ stacks-block-height u3) (len coincidence-library)))
    )
        (element-at coincidence-library random-index)
    )
)

;; Get narrative statistics
(define-read-only (get-narrative-stats (narrative-id uint))
    (match (map-get? narratives narrative-id)
        narrative (ok {
            humility-score: (get humility-score narrative),
            authenticity-rating: (get authenticity-rating narrative),
            struggle-count: (len (get struggle-elements narrative)),
            coincidence-count: (len (get coincidence-factors narrative))
        })
        ERR-NARRATIVE-NOT-FOUND
    )
)

;; Get total number of narratives created
(define-read-only (get-total-narratives)
    (var-get narrative-counter))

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

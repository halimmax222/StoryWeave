;; StoryWeave
;; A decentralized narrative publishing platform with chapter-based milestone releases

;; Constants
(define-constant PUBLISHING_EDITOR tx-sender)
(define-constant MINIMUM_READER_SUBSCRIPTION u200)
(define-constant READING_PERIOD u672) ;; ~7 days in blocks
(define-constant READER_CONSENSUS u550) ;; 55.0% represented as 550/1000
(define-constant MAX_MANUSCRIPT_ADVANCE u600000000)
(define-constant MIN_TITLE_LENGTH u8)
(define-constant MIN_SYNOPSIS_LENGTH u20)

;; Error codes
(define-constant ERR_EDITOR_ONLY (err u400))
(define-constant ERR_INVALID_MANUSCRIPT (err u401))
(define-constant ERR_DUPLICATE_SUBSCRIPTION (err u402))
(define-constant ERR_INSUFFICIENT_SUBSCRIPTION (err u403))
(define-constant ERR_READING_CLOSED (err u404))
(define-constant ERR_CHAPTER_INVALID (err u405))
(define-constant ERR_MANUSCRIPT_NOT_PUBLISHED (err u406))
(define-constant ERR_INVALID_ADVANCE (err u407))
(define-constant ERR_INVALID_CHAPTER_COUNT (err u408))
(define-constant ERR_INVALID_TITLE (err u409))
(define-constant ERR_INVALID_SYNOPSIS (err u410))

;; Data Maps and Variables
(define-map LiteraryManuscripts
    { manuscript-id: uint }
    {
        author: principal,
        story-title: (string-ascii 100),
        narrative-synopsis: (string-ascii 500),
        advance-payment: uint,
        chapter-count: uint,
        current-chapter: uint,
        submission-block: uint,
        reading-closes: uint,
        status: (string-ascii 20),
        total-endorsements: uint,
        total-rejections: uint,
        total-reader-voice: uint
    }
)

(define-map StoryChapters
    { manuscript-id: uint, chapter-id: uint }
    {
        chapter-advance: uint,
        chapter-outline: (string-ascii 200),
        status: (string-ascii 20),
        editorial-notes: (optional (string-ascii 200))
    }
)

(define-map ReaderSubscriptions
    { manuscript-id: uint, reader: principal }
    {
        subscription-fee: uint,
        endorses-story: bool,
        invested-amount: uint
    }
)

(define-map ReaderLibrary
    { reader: principal }
    { total-invested: uint }
)

(define-data-var manuscript-counter uint u0)

;; Helper function to get current block height
(define-private (get-current-block-height)
    burn-block-height
)

;; Private functions
(define-private (is-publishing-editor)
    (is-eq tx-sender PUBLISHING_EDITOR)
)

(define-private (calculate-reader-voice (subscription-fee uint))
    subscription-fee
)

(define-private (is-valid-manuscript-id (manuscript-id uint))
    (and (> manuscript-id u0) (<= manuscript-id (var-get manuscript-counter)))
)

(define-private (is-valid-chapter-id (chapter-id uint) (chapter-count uint))
    (< chapter-id chapter-count)
)

(define-private (is-valid-advance (amount uint))
    (and (> amount u0) (<= amount MAX_MANUSCRIPT_ADVANCE))
)

(define-private (is-valid-title (title (string-ascii 100)))
    (>= (len title) MIN_TITLE_LENGTH)
)

(define-private (is-valid-synopsis (synopsis (string-ascii 500)))
    (>= (len synopsis) MIN_SYNOPSIS_LENGTH)
)

(define-private (validate-and-process-subscription (endorsement-choice bool) (reader-voice uint) (manuscript-data (tuple (total-endorsements uint) (total-rejections uint) (total-reader-voice uint))))
    (let (
        (safe-endorsement (validate-endorsement-choice endorsement-choice))
        (current-endorsements (get total-endorsements manuscript-data))
        (current-rejections (get total-rejections manuscript-data))
        (current-total-voice (get total-reader-voice manuscript-data))
    )
        {
            total-endorsements: (if safe-endorsement 
                (+ current-endorsements reader-voice)
                current-endorsements
            ),
            total-rejections: (if safe-endorsement
                current-rejections
                (+ current-rejections reader-voice)
            ),
            total-reader-voice: (+ current-total-voice reader-voice)
        }
    )
)

(define-private (validate-endorsement-choice (endorsement-choice bool))
    (if endorsement-choice true false)
)

(define-private (safe-merge-manuscript-subscription (manuscript-map {
        author: principal,
        story-title: (string-ascii 100),
        narrative-synopsis: (string-ascii 500),
        advance-payment: uint,
        chapter-count: uint,
        current-chapter: uint,
        submission-block: uint,
        reading-closes: uint,
        status: (string-ascii 20),
        total-endorsements: uint,
        total-rejections: uint,
        total-reader-voice: uint
    }) 
    (subscription-updates {
        total-endorsements: uint,
        total-rejections: uint,
        total-reader-voice: uint
    }))
    (merge manuscript-map
        {
            total-endorsements: (get total-endorsements subscription-updates),
            total-rejections: (get total-rejections subscription-updates),
            total-reader-voice: (get total-reader-voice subscription-updates)
        }
    )
)

;; Public functions
(define-public (propose-literary-manuscript (story-title (string-ascii 100)) 
                                        (narrative-synopsis (string-ascii 500)) 
                                        (advance-payment uint)
                                        (chapter-count uint))
    (begin
        (asserts! (is-valid-title story-title) ERR_INVALID_TITLE)
        (asserts! (is-valid-synopsis narrative-synopsis) ERR_INVALID_SYNOPSIS)
        (asserts! (is-valid-advance advance-payment) ERR_INVALID_ADVANCE)
        (asserts! (and (> chapter-count u0) (<= chapter-count u5)) ERR_INVALID_CHAPTER_COUNT)
        
        (let ((manuscript-id (+ (var-get manuscript-counter) u1))
              (current-height (get-current-block-height)))
            (map-set LiteraryManuscripts
                { manuscript-id: manuscript-id }
                {
                    author: tx-sender,
                    story-title: story-title,
                    narrative-synopsis: narrative-synopsis,
                    advance-payment: advance-payment,
                    chapter-count: chapter-count,
                    current-chapter: u0,
                    submission-block: current-height,
                    reading-closes: (+ current-height READING_PERIOD),
                    status: "READING",
                    total-endorsements: u0,
                    total-rejections: u0,
                    total-reader-voice: u0
                }
            )
            (var-set manuscript-counter manuscript-id)
            (ok manuscript-id)
        )
    )
)

(define-public (design-story-chapter (manuscript-id uint) 
                                   (chapter-id uint)
                                   (chapter-advance uint)
                                   (chapter-outline (string-ascii 200)))
    (begin
        (asserts! (>= (len chapter-outline) MIN_SYNOPSIS_LENGTH) ERR_INVALID_SYNOPSIS)
        (let ((manuscript (unwrap! (map-get? LiteraryManuscripts {manuscript-id: manuscript-id}) ERR_INVALID_MANUSCRIPT)))
            (asserts! (is-valid-manuscript-id manuscript-id) ERR_INVALID_MANUSCRIPT)
            (asserts! (is-valid-advance chapter-advance) ERR_INVALID_ADVANCE)
            (asserts! (is-valid-chapter-id chapter-id (get chapter-count manuscript)) ERR_CHAPTER_INVALID)
            (asserts! (is-eq (get author manuscript) tx-sender) ERR_EDITOR_ONLY)
            
            (map-set StoryChapters
                { manuscript-id: manuscript-id, chapter-id: chapter-id }
                {
                    chapter-advance: chapter-advance,
                    chapter-outline: chapter-outline,
                    status: "DRAFTING",
                    editorial-notes: none
                }
            )
            (ok true)
        )
    )
)

(define-public (provide-reader-subscription (manuscript-id uint) (endorse-story bool) (subscription-fee uint))
    (let (
        (manuscript (unwrap! (map-get? LiteraryManuscripts {manuscript-id: manuscript-id}) ERR_INVALID_MANUSCRIPT))
        (current-block (get-current-block-height))
        (reader-voice (calculate-reader-voice subscription-fee))
        (safe-endorsement (validate-endorsement-choice endorse-story))
    )
        (asserts! (is-valid-manuscript-id manuscript-id) ERR_INVALID_MANUSCRIPT)
        (asserts! (>= subscription-fee MINIMUM_READER_SUBSCRIPTION) ERR_INSUFFICIENT_SUBSCRIPTION)
        (asserts! (<= current-block (get reading-closes manuscript)) ERR_READING_CLOSED)
        (asserts! (is-none (map-get? ReaderSubscriptions {manuscript-id: manuscript-id, reader: tx-sender})) ERR_DUPLICATE_SUBSCRIPTION)
        
        (try! (stx-transfer? subscription-fee tx-sender (as-contract tx-sender)))
        
        (map-set ReaderSubscriptions
            {manuscript-id: manuscript-id, reader: tx-sender}
            {
                subscription-fee: subscription-fee,
                endorses-story: safe-endorsement,
                invested-amount: subscription-fee
            }
        )
        
        (let (
            (updated-subscription (validate-and-process-subscription 
                safe-endorsement
                reader-voice
                {
                    total-endorsements: (get total-endorsements manuscript),
                    total-rejections: (get total-rejections manuscript),
                    total-reader-voice: (get total-reader-voice manuscript)
                }
            ))
        )
            (map-set LiteraryManuscripts
                {manuscript-id: manuscript-id}
                (safe-merge-manuscript-subscription manuscript updated-subscription)
            )
            (ok true)
        )
    )
)

(define-public (submit-editorial-notes 
    (manuscript-id uint)
    (chapter-id uint)
    (notes (string-ascii 200)))
    
    (let (
        (manuscript (unwrap! (map-get? LiteraryManuscripts {manuscript-id: manuscript-id}) ERR_INVALID_MANUSCRIPT))
        (chapter (unwrap! (map-get? StoryChapters {manuscript-id: manuscript-id, chapter-id: chapter-id}) ERR_CHAPTER_INVALID))
    )
        (asserts! (is-valid-manuscript-id manuscript-id) ERR_INVALID_MANUSCRIPT)
        (asserts! (is-valid-chapter-id chapter-id (get chapter-count manuscript)) ERR_CHAPTER_INVALID)
        (asserts! (is-eq (get author manuscript) tx-sender) ERR_EDITOR_ONLY)
        (asserts! (is-eq chapter-id (get current-chapter manuscript)) ERR_CHAPTER_INVALID)
        
        (map-set StoryChapters
            {manuscript-id: manuscript-id, chapter-id: chapter-id}
            (merge chapter
                {
                    status: "REVISING",
                    editorial-notes: (some notes)
                }
            )
        )
        (ok true)
    )
)

(define-public (approve-chapter-completion (manuscript-id uint) (chapter-id uint))
    (let (
        (manuscript (unwrap! (map-get? LiteraryManuscripts {manuscript-id: manuscript-id}) ERR_INVALID_MANUSCRIPT))
        (chapter (unwrap! (map-get? StoryChapters {manuscript-id: manuscript-id, chapter-id: chapter-id}) ERR_CHAPTER_INVALID))
    )
        (asserts! (is-valid-manuscript-id manuscript-id) ERR_INVALID_MANUSCRIPT)
        (asserts! (is-valid-chapter-id chapter-id (get chapter-count manuscript)) ERR_CHAPTER_INVALID)
        (asserts! (is-publishing-editor) ERR_EDITOR_ONLY)
        
        (try! (as-contract (stx-transfer? (get chapter-advance chapter) tx-sender (get author manuscript))))
        
        (map-set StoryChapters
            {manuscript-id: manuscript-id, chapter-id: chapter-id}
            (merge chapter {status: "PUBLISHED"})
        )
        
        (map-set LiteraryManuscripts
            {manuscript-id: manuscript-id}
            (merge manuscript
                {
                    current-chapter: (+ chapter-id u1),
                    status: (if (>= (+ chapter-id u1) (get chapter-count manuscript))
                        "BESTSELLER"
                        "READING"
                    )
                }
            )
        )
        (ok true)
    )
)

;; Read-only functions
(define-read-only (get-literary-manuscript (manuscript-id uint))
    (map-get? LiteraryManuscripts {manuscript-id: manuscript-id})
)

(define-read-only (get-story-chapter (manuscript-id uint) (chapter-id uint))
    (map-get? StoryChapters {manuscript-id: manuscript-id, chapter-id: chapter-id})
)

(define-read-only (get-reader-subscription (manuscript-id uint) (reader principal))
    (map-get? ReaderSubscriptions {manuscript-id: manuscript-id, reader: reader})
)

(define-read-only (get-manuscript-verdict (manuscript-id uint))
    (let ((manuscript (unwrap! (map-get? LiteraryManuscripts {manuscript-id: manuscript-id}) ERR_INVALID_MANUSCRIPT))
          (current-block (get-current-block-height)))
        (asserts! (is-valid-manuscript-id manuscript-id) ERR_INVALID_MANUSCRIPT)
        (if (>= current-block (get reading-closes manuscript))
            (let (
                (total-voice (get total-reader-voice manuscript))
                (endorsement-support (get total-endorsements manuscript))
            )
                (if (and
                    (> total-voice u0)
                    (>= (* endorsement-support u1000) (* total-voice READER_CONSENSUS))
                )
                    (ok "PUBLISHED")
                    (ok "REJECTED")
                )
            )
            (ok "READING_ACTIVE")
        )
    )
)

(define-read-only (get-manuscript-counter)
    (var-get manuscript-counter)
)

(define-read-only (get-reader-library (reader principal))
    (default-to { total-invested: u0 } (map-get? ReaderLibrary { reader: reader }))
)
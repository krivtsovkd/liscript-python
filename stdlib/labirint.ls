(def width 5 height 4)

(def rivers '(((0 3) (0 2) (0 1) (0 0))
              ((3 3) (3 2) (3 1) (2 1))))

(def holes '(((2 0) (4 0)) ((1 2) (4 3))))

; (def range0wm1 (range 0 (- width 1)))
; (def range0hm1 (range 0 (- height 1)))

; (def h-div (apply ++ (cons "+" (repeat width "---+"))))
; (def h-div (reduce ++ "+" (repeat width "---+")))
; (def h-div (reduce (lambda (acc _) (++ acc "---+")) "+" range0wm1))
; (def h-div (n-times width (lambda (s) (++ s "---+")) "+"))
(def h-div (loop (i 0 acc "+") (cond (>= i width) acc (recur (+ i 1) (++ acc "---+")))))

; (def blank (reduce ++ "|" (repeat width "   |")))
; (def blank (reduce (lambda (acc _) (++ acc "   |")) "|" range0wm1))
; (def blank (n-times width (lambda (s) (++ s "   |")) "|"))
(def blank (loop (i 0 acc "|") (cond (>= i width) acc (recur (+ i 1) (++ acc "   |")))))

(defn int-from (n) (cons n (int-from (+ n 1))))
(def from0 (int-from 0))

(defn show-cell (x-y current-position)
  (def river-numbers
    (filter
      (lambda (ri) (contains? x-y (car ri)))
      (zip-with list rivers from0)))
  (def river-number (cond (nil? river-numbers) false (car (cdr (car river-numbers)))))
  (def big? (and (not (= false river-number)) (= x-y (car (list-ref river-number rivers)))))

  (def hole-numbers
    (filter
      (lambda (hi) (contains? x-y (car hi)))
      (zip-with list holes from0)))
  (def hole-number (cond (nil? hole-numbers) false (car (cdr (car hole-numbers)))))

  (def postfix (cond (= x-y current-position) "@|" " |"))

  (cond
    (not (= false river-number)) (++ (cond big? "R" "r") (+ 1 river-number) postfix)
    (not (= false hole-number)) (++ " " (+ 1 hole-number) postfix)
    (++ "  " postfix)))

(defn show-row (y current-position)
  ; (def payload (apply ++
  ;   (map
  ;     (lambda (x) (show-cell (list x y) current-position))
  ;     range0wm1)))
  ; (def payload
  ;   (reduce
  ;     (lambda (acc x) (++ acc (show-cell (list x y) current-position)))
  ;     ""
  ;     range0wm1))
  ; (def payload
  ;   (n-times-i
  ;     width
  ;     (lambda (x acc) (++ acc (show-cell (list x y) current-position)))
  ;     ""))
  (def payload
    (loop (x 0 acc "")
      (cond (>= x width) acc (recur (+ x 1) (++ acc (show-cell (list x y) current-position))))))
  (++ blank \n "|" payload \n blank \n h-div \n))

; (defn show-map (current-position)
;   (++ h-div \n
;     (apply ++
;       (map
;         (lambda (y) (show-row y current-position))
;         range0hm1))))
; (defn show-map (current-position)
;   (++ h-div \n
;     (reduce
;       (lambda (acc y) (++ acc (show-row y current-position)))
;       ""
;       range0hm1)))
; (defn show-map (current-position)
;   (++ h-div \n
;     (n-times-i
;       height
;       (lambda (y acc) (++ acc (show-row y current-position)))
;       "")))
(defn show-map (current-position)
  (++ h-div \n
    (loop (y 0 acc "")
      (cond (>= y height) acc (recur (+ y 1) (++ acc (show-row y current-position)))))))

; (defn get-lake (position) ; pos or false
;   (def river-numbers
;     (filter
;       (lambda (ri) (contains? position (car ri)))
;       (zip-with list rivers from0)))
;   (cond
;     (nil? river-numbers) false
;     (list (car (list-ref (car (cdr (car river-numbers))) rivers)) "river")))

(defn get-lake (rs x-y)
  (cond
    (nil? rs) false
    (contains? x-y (car rs)) (list (car (car rs)) "river")
    (get-lake (cdr rs) x-y)))

(defn get-cohole (hs x-y idx)
  (cond
    (nil? hs) false
    (contains? x-y (car hs))
      (list (car (filter (lambda (h) (not (= h x-y))) (car hs))) (++ "hole " idx))
    (get-cohole (cdr hs) x-y (+ idx 1))))

(defn step (current-position direction) ; (new-pos desc)
  (def new-pos (zip-with + current-position direction))
  (cond
    (not (and (< -1 (car new-pos) width)
              (< -1 (car (cdr new-pos)) height)))
      (list current-position "wall")
    (do
      (def lake-description (get-lake rivers new-pos))
      (def cohole-description (get-cohole holes new-pos 1))
      (cond
        (not (= false lake-description)) lake-description
        (not (= false cohole-description)) cohole-description
        (list new-pos "empty")))))

(def one-hundred-enters (apply ++ (repeat 100 \n)))

; (defn run (current-position)
;   (def cmd (++ (read ">>>")))

;   (def zzz
;     (cond
;       (= cmd 'a) (step current-position '(-1 0))
;       (= cmd 's) (step current-position '(0 1))
;       (= cmd 'w) (step current-position '(0 -1))
;       (= cmd 'd) (step current-position '(1 0))
;       (= cmd 'q) nil
;       (list current-position "unknown key")))

;   (cond
;     (nil? zzz) (print "goodbye")
;     (do
;       (print one-hundred-enters)
;       (print (show-map (car zzz)))
;       (print (car (cdr zzz)))
;       (run (car zzz)))))

(defn get-new-dir ()
  (def cmd (++ (read ">>>")))
  (cond
    (= cmd 'a) '(-1 0)
    (= cmd 's) '(0 1)
    (= cmd 'w) '(0 -1)
    (= cmd 'd) '(1 0)
    (= cmd 'q) nil
    (= cmd 'm) 'm
    (do (print "unknown key") (get-new-dir))))

(defn run (current-position direction show-map?)
  (def zzz (step current-position direction))
  (cond show-map? (print one-hundred-enters))
  (cond show-map? (print (show-map (car zzz))))
  (print (car (cdr zzz)))

  (def new-dir (get-new-dir))

  (cond
    (nil? new-dir) (print "goodbye")
    (= 'm new-dir) (run (car zzz) '(0 0) (not show-map?))
    (run (car zzz) new-dir show-map?)))

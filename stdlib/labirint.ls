; TODO ask loop, идиоматику без лишних дефов
(defn game (width height river-count river-len hole-count start-position seed)

; ---- map generation

  (cond
    (< (* width height) (+ (* river-count river-len) (* hole-count 2)))
      (error (++ "Not enough cells, " (+ (* river-count river-len) (* hole-count 2)) " needed, only " (* width height) " available"))
    nil)

  (defn random (seed)
    (lambda (limit)
      (do
        (set! seed (% (+ 12345 (* seed 1103515245)) 2147483648))
        (% seed limit))))
  (def rand (random seed))

  (defn extract-random (l)
    (def idx (rand (length l)))
    (list (list-ref idx l)
      (append (take idx l) (drop (+ idx 1) l))))

  (defn get-all-coords (idx)
    (cond
      (< idx 0) nil
      (cons
        (list (% idx width) (/ idx width))
        (get-all-coords (- idx 1)))))
  (def all-coords (get-all-coords (- (* width height) 1)))

  (defn remove-elem (e l) (filter (lambda (x) (not (= x e))) l))

  (def all-directions '((0 1) (1 0) (0 -1) (-1 0)))

  (defn cell-neighbors (cell free-cells)
    (filter
      (lambda (c)
        (contains? (zip-with - cell c) all-directions))
    free-cells))

  (defn try-generate-river (free-cells river-len)
    (eval (pm '(first-cell left-cells) (extract-random free-cells)))
    (defn go (neighbors left-cells acc)
      (cond
        (>= (length acc) river-len) (list acc left-cells)
        (nil? neighbors) false
        (do
          (eval (pm '(rand-neighbor left-neighbors) (extract-random neighbors)))
          (def new-cells (remove-elem rand-neighbor left-cells))
          (def new-neighbors (cell-neighbors rand-neighbor new-cells))

          (def result (go new-neighbors new-cells (cons rand-neighbor acc)))
          (cond
            (= result false) (go left-neighbors left-cells acc)
            result))))

    (go (cell-neighbors first-cell left-cells) left-cells (list first-cell)))

  (defn try-generate-rivers (free-cells river-count river-len acc)
    (cond
      (<= river-count 0) (list acc free-cells)
      (eval (pm '(river left-cells) (try-generate-river free-cells river-len)))
        (try-generate-rivers left-cells (- river-count 1) river-len (cons river acc))
      false))

  (defn generate-rivers (free-cells river-count river-len retry-count)
    (cond
      (<= retry-count 0) false
      (eval (pm '(rivers left-cells) (try-generate-rivers free-cells river-count river-len nil)))
        (list rivers left-cells)
      (generate-rivers free-cells river-count river-len (- retry-count 1))))

  (defn generate-holes (free-cells hole-count acc)
    (cond
      (<= hole-count 0) (list acc free-cells)
      (do
        (eval (pm '(hole-1 left-cells-1) (extract-random free-cells)))
        (eval (pm '(hole-2 left-cells-2) (extract-random left-cells-1)))
        (generate-holes left-cells-2 (- hole-count 1) (cons (list hole-1 hole-2) acc)))))

  (cond
    (eval (pm '(rivers free-cells-after-rivers) (generate-rivers all-coords river-count river-len 10))) nil
    (error "Could not generate rivers, try again or with smaller/fewer rivers"))

  (cond
    (eval (pm '(holes free-cells-after-holes) (generate-holes free-cells-after-rivers hole-count nil))) nil
    (error "Could not generate holes, try again with fewer holes"))

  ; (def holes nil)
  ; (def rivers '(((0 0) (1 0) (1 1) (0 1)))) ; test impossible river

; ----- gameplay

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

; ----- map checking

  (defn max (a b) (cond (> a b) a b))

  (def reachable-cell-count (- (* width height) (* river-count (max 0 (- river-len 1)))))

  (defn compose (f g) (lambda (x) (f (g x))))

  (defn reachable-from (c)
    (map (compose car (step c)) all-directions))

  (defn good-cells? (current-cells)
    (def cur-len (length current-cells))
    (cond
      (= cur-len reachable-cell-count) true
      (do
        (def new-cells (distinct (concat (cons current-cells (map reachable-from current-cells)))))
        (cond
          (= cur-len (length new-cells)) false
          (good-cells? new-cells)))))

  (defn good-cell? (c) (good-cells? (list c)))

  (def reachable-cells (distinct (map (lambda (c) (car (step c '(0 0)))) all-coords)))
  (def good-field? (all good-cell? reachable-cells))

  (cond
    good-field? (run start-position '(0 0) false)
    (do (print "retrying") (game width height river-count river-len hole-count start-position (inc seed)))))

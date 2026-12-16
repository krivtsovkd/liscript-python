(def error panic)
(def nil '())
(def nil? (lambda (l) (= l nil)))
(def list (lambda () rest-args))
(def list? (lambda (l) (= "list" (typeof l))))
(def symbol? (lambda (s) (= "symbol" (typeof s))))
(def \n "
")

(def benchmark (lambda (label f)
  (do
    (def benchmark-start-time (current-time))
    (eval f)
    (def time-taken-s (- (current-time) benchmark-start-time))
    (def time-taken-real (cond (>= time-taken-s 1.0) time-taken-s (* time-taken-s 1000.0)))
    (def time-taken-unit (cond (>= time-taken-s 1.0) "s" "ms"))
    (print "Benchmark" label "took" time-taken-real time-taken-unit))))

; (def defracro (racro (name args body) (def name (racro args body))))

(defmacro defn (name args)
  (list def name
    (list lambda args
      (cond
        (nil? rest-args) nil
        (nil? (cdr rest-args)) (car rest-args)
        (cons do rest-args)))))

(defmacro += (name n) (list set! name (list + name n)))
(defmacro -= (name n) (list set! name (list - name n)))

; ---- bools

; (defmacro or-impl (z)
;   (cond
;     (nil? z) false
;     (list cond (car z) true (list 'or-impl (cdr z)))))

; (defmacro or () (list 'or-impl rest-args))

(defmacro or ()
  (cond
    (nil? rest-args) false
    (nil? (cdr rest-args)) (car rest-args)
    (list cond (car rest-args) true (cons 'or (cdr rest-args)))))

(defmacro and ()
  (cond
    (nil? rest-args) true
    (nil? (cdr rest-args)) (car rest-args)
    (list cond (car rest-args) (cons 'and (cdr rest-args)) false)))

; (defmacro prepend-1-m (a l) (cons a l))
; (defmacro prepend-2-m (a b l) (cons a (cons b l)))

; (defmacro or-impl ()
;   (cond
;     (nil? rest-args) '(false)
;     (nil? (cdr rest-args)) rest-args
;     (list 'prepend-2-m (car rest-args) true (cons 'or-impl (cdr rest-args)))))

; (defmacro or ()
;   (cond
;     (nil? rest-args) false
;     (nil? (cdr rest-args)) (car rest-args)
;     (list 'prepend-1-m cond (cons 'or-impl rest-args))))

; (defmacro or ()
;   (cond
;     (nil? rest-args) false
;     (nil? (cdr rest-args)) (car rest-args)
;     (cons cond (intersperse true rest-args))))

; (defracro or () (eval (cons cond (intersperse true 'rest-args))))

(defn not (b) (= false b))

; (defn and-codegen (l)
;   (cond
;     (nil? l) true
;     (list cond (car l) (and-codegen (cdr l)) false)))

; (defracro and () (eval (and-codegen 'rest-args)))

; ---- no more bools

; (def defn-codegen (lambda (name args body)
;   (list def name
;     (list lambda args
;       (cond
;         (nil? body) nil
;         (nil? (cdr body)) (car body)
;         (cons do body))))))

; (defracro defn (name args) (eval (defn-codegen 'name 'args 'rest-args)))

(defn t (a) (print "t: " a) a)

(defn fix (f) (f f))

(def deep-map (fix (lambda (self f l)
  (cond
    (list? l)
      (cond
        (nil? l) nil
        (cons ((self self) f (car l)) ((self self) f (cdr l))))
    (f l)))))

; (defn fix-recursive-body (name body) (deep-map (lambda (e) (cond (= e name) (list e e) e)) body))

; (def defnrec-codegen (lambda (name args body)
;   (list def name
;     (list fix
;       (list lambda args
;         (cond
;           (nil? body) nil
;           (nil? (cdr body)) (car body)
;           (cons do body)))))))

; (defracro defnrec (name args) (eval (defnrec-codegen 'name (cons 'name 'args) (fix-recursive-body 'name 'rest-args))))

; (defn defnrec-codegen (name args body)
;   (list def name
;     (list fix
;       (list lambda args
;         (cons do
;           (cons (list def name (list name name)) body))))))

; (defracro defnrec (name args) (eval (defnrec-codegen 'name (cons 'name 'args) 'rest-args)))

(defn intersperse (e l)
  (cond
    (nil? l) nil
    (nil? (cdr l)) l
    (cons (car l) (cons e (intersperse e (cdr l))))))

(defn inc (a) (+ a 1))

(defn n-times (n f x)
  (cond
    (<= n 0) x
    (n-times (- n 1) f (f x))))

; (defn n-times-i-core (i n f x)
;   (cond
;     (>= i n) x
;     (n-times-i-core (+ i 1) n f (f i x))))
; (def n-times-i (n-times-i-core 0))

(defn list-ref (i l)
  (cond
    (< i 0) (error "Index < 0")
    (nil? l) (error "Index out of bounds")
    (= i 0) (car l)
    (list-ref (- i 1) (cdr l))))

(defn range-naive (from to)
  (cond
    (> from to) nil
    (cons from (range-naive (+ from 1) to))))

(defn range-impl (acc from to)
  (cond
    (> from to) acc
    (range-impl (cons to acc) from (- to 1))))
(def range (range-impl nil))

(defn take (n l)
  (cond
    (<= n 0) nil
    (nil? l) nil
    (cons (car l) (take (- n 1) (cdr l)))))

(defn drop (n l)
  (cond
    (<= n 0) l
    (nil? l) nil
    (drop (- n 1) (cdr l))))

(defn do-seq (f l)
  (cond
    (nil? l) nil
    (do (f (car l)) (do-seq f (cdr l)))))

(defn map (f l)
  (cond
    (nil? l) nil
    (cons (f (car l)) (map f (cdr l)))))

(defn map-reverse-impl (acc f l)
  (cond
    (nil? l) acc
    (map-reverse-impl (cons (f (car l)) acc) f (cdr l))))
(def map-reverse (map-reverse-impl nil))

; (defn init (length func) (map func (range 0 (- length 1))))

(defn zip-with (f xs ys)
  (cond
    (nil? xs) nil
    (nil? ys) nil
    (cons (f (car xs) (car ys)) (zip-with f (cdr xs) (cdr ys)))))

(defn repeat-impl (acc len e)
  (cond
    (<= len 0) acc
    (repeat-impl (cons e acc) (- len 1) e)))

(def repeat (repeat-impl nil))

(defn filter-def (f l)
  (cond
    (nil? l) nil
    (do
      (def rest (filter-def f (cdr l)))
      (cond
        (f (car l)) (cons (car l) rest)
        rest))))

(defn filter (f l)
  (cond
    (nil? l) nil
    (f (car l)) (cons (car l) (filter f (cdr l)))
    (filter f (cdr l))))

(defn filter-reverse-impl (acc f l)
  (cond
    (nil? l) acc
    (filter-reverse-impl
      (cond (f (car l)) (cons (car l) acc) acc)
      f
      (cdr l))))

(def filter-reverse (filter-reverse-impl nil))

(defn filter-tco (f l) (reverse (filter-reverse f l)))

(defn reduce (f acc l)
  (cond
    (nil? l) acc
    (reduce f (f acc (car l)) (cdr l))))
(def foldl reduce)

(defn foldr (f acc l)
  (cond
    (nil? l) acc
    (f (foldr f acc (cdr l)) (car l))))

; (defn append (a b)
;   (cond
;     (nil? a) b
;     (cons (car a) (append (cdr a) b))))

(defn append (a b) (foldr (lambda (acc v) (cons v acc)) b a))
(defn append-reverse (a b)
  (cond
    (nil? a) b
    (append-reverse (cdr a) (cons (car a) b))))

; (def length (reduce (lambda (acc e) (+ 1 acc)) 0))
(def length (reduce inc 0))
(def reverse (reduce (lambda (acc x) (cons x acc)) nil))

(defn map-tco (f l) (reverse (map-reverse f l)))

(defn all (f l)
  (cond
    (nil? l) true
    (f (car l)) (all f (cdr l))
    false))

(defn any (f l)
  (cond
    (nil? l) false
    (f (car l)) true
    (any f (cdr l))))

(defn contains? (elem l) (any (lambda (e) (= e elem)) l))

(defn distinct (l)
  (cond
    (nil? l) nil
    (contains? (car l) (cdr l)) (distinct (cdr l))
    (cons (car l) (distinct (cdr l)))))

(defn distinct-reverse-impl (acc l)
  (cond
    (nil? l) acc
    (contains? (car l) (cdr l)) (distinct-reverse-impl acc (cdr l))
    (distinct-reverse-impl (cons (car l) acc) (cdr l))))

(def distinct-reverse (distinct-reverse-impl nil))

(defn distinct-tco (l) (reverse (distinct-reverse l)))

(defn merge (a b)
  (cond
    (nil? a) b
    (nil? b) a
    (< (car a) (car b)) (cons (car a) (merge (cdr a) b))
    (cons (car b) (merge a (cdr b)))))

(defn merge-sort (l)
  (cond
    (nil? l) nil
    (nil? (cdr l)) l
    (do
      (def
        half-len (/ (length l) 2)
        lh (take half-len l)
        rh (drop half-len l))
      (merge (merge-sort lh) (merge-sort rh)))))

; begin pattern matching

(defn maybe-append (a b)
  (cond
    (= a false) false
    (= b false) false
    (append a b)))

; (s1 v1 s2 v2 ...) | false
(defn pm-codegen (t v)
  (cond
    (symbol? t) (cond (= t '_) nil (list t (list quote v))) ; (a 1) (b 2) -> (a 1 b 2)
    (list? t)
      (cond
        (not (list? v)) false
        (and (nil? t) (nil? v)) nil
        (nil? t) false
        (= '& (car t))
          (cond
            (nil? (cdr t)) (error "Expected symbol after & in pattern match")
            (not (nil? (cdr (cdr t)))) (error "Expected 1 symbol after & in pattern match")
            (not (symbol? (car (cdr t)))) (error (++ "Expected symbol after & in pattern match, got " (car (cdr t))))
            (= (car (cdr t)) '_) nil
            (list (car (cdr t)) (list quote v)))
        (nil? v) false
        (maybe-append (pm-codegen (car t) (car v)) (pm-codegen (cdr t) (cdr v))))
    (= t v) nil
    false))

(defn pm-final (t v)
  (def code (pm-codegen t v))
  (cond
    (= code false) false
    (list do (cons def code) true)))

; (defracro pm (t v) (eval (pm-final 't v)))
(def pm pm-final)

; (defn map1 (f l)
;   (cond
;     (pm (x & xs) l) (cons (f x) (map1 f xs))
;     nil))

; end pattern matching

; (defracro += (name n) (set! name (+ name n)))
; (defracro -= (name n) (set! name (- name n)))

; (defn while-codegen (condition body)
;   (list fix
;       (list lambda '(__f)
;         (list cond condition
;           (append (cons do body) '((__f __f)))
;         nil))))
; (defracro while (condition) (eval (while-codegen 'condition 'rest-args)))


(defmacro while (condition)
  (list fix
    (list lambda '(__f)
      (list cond condition
        (append (cons do rest-args) '((__f __f)))
      nil))))


; (defn while-codegen (condition body)
;   (list (list lambda nil
;       (list do
;         (list def 'while-recursive (list lambda nil
;           (list cond condition (append (cons do body) '((while-recursive))) nil)))
;       '(while-recursive)))))
; (defracro while (condition) (eval (while-codegen 'condition 'rest-args)))

; (defn when-codegen (condition body)
;     (list cond condition (cons do body)))

; (defracro when (condition) (eval (when-codegen 'condition 'rest-args)))

(defmacro when (condition)
    (list cond condition (cons do rest-args)))

; TODO tests
; TODO consider foldr
(def concat
  (reduce (lambda (acc e) (append acc e)) nil))

(defn id (x) x)
(defn cons! (e l) (cons e l))

(defn apply (f args) (eval (cons f args)))

(defn take-even (l)
  (cond
    (nil? l) nil
    (nil? (cdr l)) l
    (cons (car l) (take-even (cdr (cdr l))))))

; loop
; (loop (acc ""
;        i 0)
;   (print acc)
;   (print i)
;   (cond (>= i n) acc (recur (++ acc "vasya") (+ i 1))))

; ((lambda ()
;   (do
;     (def recur
;       (lambda (acc i) (do (print acc) (print i) (cond (>= i n) acc (recur (++ acc "vasya") (+ i 1))))))
;     (recur "" 0))))
(defmacro loop (args)
  (list
    (list lambda nil
      (list do
        (list def 'recur
          (list lambda (take-even args) (cons do rest-args)))
        (cons 'recur (take-even (cdr args)))))))

(defn strictify! (x) (cond (list? x) (++ x)) x)

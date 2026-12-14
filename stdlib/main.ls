; (defn sum0 (n) (cond (= n 0) 0 (+ n (sum0 (- n 1)))))

; (def x 0)
; (defn sum1 (acc n)
;   (cond
;     (= n 0) acc
;     (do
;       (set! x (+ x 1))
;       (sum1 (+ acc n) (- n 1)))))



; (def k 0)
; (while-core (< k 10) (print k) (+= k 1))
; (print k)












; want:
; (do (def while-lambda (lambda () (cond condition (do body (while-lambda)) nil))) (while-lambda))
; (fix (lambda (f) (cond condition (do body (f f)) nil)))

; (defn while-codegen (condition body)
;   (list fix
;       (list lambda '(f)
;         (list cond condition
;           (list do
;             (cond
;               (nil? body) nil
;               (nil? (cdr body)) (car body)
;               (cons do body))
;           '(f f))
;         nil))))
; (defracro while (condition) (eval (while-codegen 'condition 'rest-args)))






; (while-core (< k 10) (print k) (+= k 1))

; (def k 0)
; (while (< k 10000) (print k) (+= k 1))

; (while (< k 5)
;   (print "------")
;   (+= k 1)
;   (def a 0)
;   (while (< a 5)
;     (+= a 1)
;     (print a k)))

; (def i 0 sum 0)
; (while (< i 5)
;   (def j 0)
;   (while (< j 5) (+= sum j) (+= j 1))
;   (+= i 1))

; sum

; (def a 0)
; (while (< a 5)
;   (+= a 1)
;   (def b 0)
;   (while (< b 5)
;     (print a b)
;     (+= b 1))
;   (print "--------"))











; class Account:
;     def __init__(self):
;         self.value = 0

;     def value(self):
;         return self.value

;     def withdraw(self, value):
;         if (value > self.value):
;             raise

;         self.value -= value
;         return self.value

;     def add(self, value):
;         self.value += value
;         return self.value

; (defn account (value)
;   (defn add (v) (+= value v) value)

;   (defn withdraw (v)
;     (cond
;       (> v value) (error "ono")
;       (do (-= value v) value)))

;   (lambda (input) (eval input)))




; (defn account (balance)
;   (defn add (value) (+= balance value) balance)
;   (defn sub (value) (-= balance value) balance)

;   (lambda (input) (eval input)))

; (defn hash-map ()
;   (defn dispatch (v) (eval v))
;   (defn set (k v) (eval (list eval-in dispatch (list eval (list def k v)))))
;   (defn get (k) (eval (list eval-in dispatch (list eval k))))

;   dispatch)




; (defn id (x) x)

; (defn sum (cont n)
;   (cond
;     (<= n 0) (cont 0)
;     (sum (lambda (x) (cont (+ n x))) (- n 1))))

; (defn map-cps (cont f l)
;   (cond
;     (nil? l) (cont nil)
;     (map-cps (lambda (x) (cont (cons (f (car l)) x))) f (cdr l))))

; ; cont = id
; ; cont = (lambda (x) (cont (cons (f (car l)) x)))
; ; cont = (lambda (x) ((^^^) (cons (f (car l)) x)))

; (defn foldr-cps (cont f a l)
;   (cond
;     (nil? l) (cont a)
;     (foldr-cps (lambda (x) (cont (f x (car l)))) f a (cdr l))))

; (defracro while (condition) (while-codegen 'condition 'rest-args))

; (def k 0)
; (while (< k 2) (print k) (+= k 1))
















































; (def x 1)
; (while (< x 10)
;   (def y 1)
;   (while (< y 10) (+= y 1) (print x y))
;   (+= x 1))


; (defn cons-strict! (a b) (append (list a) b))

; (def l '(2))
; ; (set! l (cons 1 l))
; ; (set! l (append '(1) l))
; (set! l (cons-strict! 1 l))
; (print l)





































; (defn cons! (e l) (cons e l))

; (def l '(2))
; (set! l (cons! 1 l))

; (def l '(1 2 3))
; (def n (cons! 0 (cdr l)))
; (set! l (cons! 42 n))

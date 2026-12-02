(def ones (cons 1 ones))

(def fibs2 (cons 0 (cons 1 (zip-with + fibs2 (cdr fibs2)))))

(defn int-from (n) (cons n (int-from (+ n 1))))
(def nats (int-from 1))

(defn scale (x s) (map (lambda (e) (* e x)) s))
(defn merge (a b)
  (cond
    (< (car a) (car b)) (cons (car a) (merge (cdr a) b))
    (> (car a) (car b)) (cons (car b) (merge a (cdr b)))
    (cons (car a) (merge (cdr a) (cdr b)))))

(def ham (cons 1 (merge (scale 2 ham) (merge (scale 3 ham) (scale 5 ham)))))

(def primes-bert
  (cons 2 (filter (bert-iter primes-bert) (int-from 3))))

(defn bert-iter (s n)
  (cond
    (< n (* (car s) (car s))) true
    (= 0 (% n (car s))) false
    (bert-iter (cdr s) n)))

(defn partial-sums (s) (cons (car s)
  (map (lambda (n) (+ n (car s))) (partial-sums (cdr s)))))

(defn partial-sums-core (acc s) (cons (+ acc (car s)) (partial-sums-core (+ acc (car s)) (cdr s))))
(def partial-sums2 (partial-sums-core 0))

(defn s-integrate (s)
  (defn go (n s) (cons (/ (car s) n) (go (+ n 1) (cdr s)) ))
  (go 1.0 s))

; stream: 1 / 1, 1 / 2!, 1 / 3!, 1 / 4!, ...
; (defn aaa-core (acc) (cons (/ 1.0 acc) (aaa-core (+ acc 1.0) (cdr s))))

(def s-exp (cons 1.0 (s-integrate s-exp)))

(def s-sin (cons 0.0 (s-integrate s-cos)))
(def s-cos (cons 1.0 (s-integrate (scale -1.0 s-sin))))

(defn s-sqrt (x))

; x^2 - a = 0
; x_0 = 1

(defn average (x y) (/ (+ x y) 2))
(defn sqrt-improve (guess x) (average guess (/ x guess)))
(defn sqrt-stream (x)
  (defn r () (map (lambda (guess) (sqrt-improve guess x)) (sqrt-stream x)))
  (cons 1.0 (r)))

; 1 / 1, - 1 / 3, + 1 / 5, - 1 / 7, ...

; (defn pi1-core (a) (cons a (pi1-core (+ a 2))))
; (def pi1 (pi1-core 1))
; (def pi-signed (cons (car pi1) (map (lambda (x) (* -1.0 x)) (cdr pi-signed))))

; (def oneminusone (cons 1 (cons -1 oneminusone)))
; (def pi (map (lambda (x) (/ 4.0 x)) (zip-with * pi1 oneminusone)))

(defn pi-core (a sign) (cons (/ sign a) (pi-core (+ a 2.0) (- 0 sign))))
(def pi (partial-sums (pi-core 1.0 4.0)))

(defn euler-transform (s)
  (defn square (x) (* x x))
  (def s0 (list-ref 0 s))
  (def s1 (list-ref 1 s))
  (def s2 (list-ref 2 s))
  (cons (- s2 (/ (square (- s2 s1)) (+ s0 (* -2 s1) s2))) (euler-transform (cdr s))))

(defn make-tableau (t s) (cons s (make-tableau t (t s))))
(defn accelerated-sequence (s) (map car (make-tableau euler-transform s)))

; возможная домашка : permutations на бесконечных списках

; 1 2 3 4 5 ...
; result: (1 2 3 4 5 ...) (1 2 3 4 5 ...) ...
; ... (2 1 3 4 5 ...) ... 💥

(defn s-nats-nats-core (n) (cons (int-from n) (s-nats-nats-core (+ n 1))))
(def s-nats-nats (s-nats-nats-core 1))

class LazyCDR:
    def __init__(self, v, e, f):
        self.v = v
        self.e = e
        self.f = f


class List:
    def __init__(self, car, cdr):
        self.car = car
        self.cdr = cdr


def is_cons_list(val):
    return isinstance(val, List)


def is_lazy_cons_list(val):
    return is_cons_list(val) and isinstance(val.cdr, LazyCDR)


def cons(car, cdr):
    return List(car, cdr)


def car(list):
    return list.car


# def cdr(list):
#     cdr = list.cdr
#     if isinstance(cdr, LazyCDR):
#         r = cdr.f(cdr.v, cdr.e, False)
#         list.cdr = r
#         return r
#     else:
#         return cdr

def cdr(list):
    if isinstance(list.cdr, LazyCDR):
        list.cdr = list.cdr.f(list.cdr.v, list.cdr.e, False)

    if not is_cons_list(list.cdr):
        raise ValueError("expected list in cdr")
    return list.cdr





# def is_cons_list(val):
#     return type(val) is tuple


# def cons(car, cdr):
#     return (car, cdr)


# def car(list):
#     return list[0]


# def cdr(list):
#     return list[1]


# lambda impl start
# def is_cons_list(val):
#     return callable(val)


# def cons(car, cdr):
#     return lambda f: f(car, cdr)


# def fst(x, y):
#     return x


# def snd(x, y):
#     return y


# def car(list):
#     return list(fst)


# def cdr(list):
#     return list(snd)


nil = cons(None, None)


def is_nil(lst):
    return lst == nil

import symbol
import show
from settings import settings


class Env:
    def __init__(self, parent):
        self.parent = parent
        self.values = dict()

    def define(self, sym, val):
        if settings.immutable_mode and symbol.name(sym) in self.values:
            raise ValueError("Cant mutate value: " + symbol.name(sym))
        self.values[symbol.name(sym)] = val

    def get(self, sym):
        sym_name = symbol.name(sym)
        cur = self
        while not (cur is None):
            if sym_name in cur.values:
                return cur.values[sym_name]
            cur = cur.parent

        if settings.auto_quoting:
            return sym
        else:
            raise ValueError("Uninitialized variable: " + symbol.name(sym))

    # TODO setting
    def set(self, sym, val):
        sym_name = symbol.name(sym)
        cur = self
        while not (cur is None):
            if sym_name in cur.values:
                cur.values[sym_name] = val
                return
            cur = cur.parent

        raise ValueError("Undefined symbol: " + symbol.name(sym))

        # if settings.immutable_mode and symbol.name(sym) in self.values:
        #     raise ValueError("Cant mutate value: " + symbol.name(sym))
        # self.values[symbol.name(sym)] = val

    def print(self):
        print("env:")
        for k in self.values.keys():
            print(k, ":", show.show_ast(self.values[k]))
        print()


runtime_env = Env(None)
macro_env = Env(None)

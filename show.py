import symbol
import lst
import enums
import ldambda


def show_ast(ast):
    if type(ast) is bool:
        return "true" if ast else "false"
    elif symbol.is_symbol(ast):
        return str(symbol.name(ast))
    elif type(ast) is str:
        return '"' + ast + '"'
    elif lst.is_cons_list(ast):
        # TODO use " ".join(out)
        out = "("
        while not lst.is_nil(ast):
            out += show_ast(lst.car(ast)) + " "
            ast = lst.cdr(ast)

        if out[-1] == " ":
            out = out[:-1]

        out += ")"
        return out
    elif ast in enums.ValuesToString:
        return enums.ValuesToString[ast]
    elif isinstance(ast, ldambda.Lambda):
        return f"({enums.ValuesToString[enums.SF.LAMBDA]} {show_ast(ast.args)} {show_ast(ast.body)})"
    elif isinstance(ast, ldambda.Dambda):
        return f"({enums.ValuesToString[enums.SF.DAMBDA]} {show_ast(ast.args)} {show_ast(ast.body)})"
    # elif isinstance(ast, ldambda.Racro):
    #     return f"({enums.ValuesToString[enums.SF.RACRO]} {show_ast(ast.args)} {show_ast(ast.body)})"

    return str(ast)


# def show_ast(ast):
#     if type(ast) is bool:
#         return "true" if ast else "false"
#     elif symbol.is_symbol(ast):
#         return str(symbol.name(ast))
#     elif type(ast) is str:
#         return '"' + ast + '"'
#     elif lst.is_cons_list(ast):
#         # TODO use " ".join(out)
#         out = "("
#         while not lst.is_nil(ast):
#             out += show_ast(lst.car(ast)) + " "
#             if lst.is_lazy_cons_list(ast):
#                 out += "..."
#                 break

#             ast = lst.cdr(ast)

#         if out[-1] == " ":
#             out = out[:-1]

#         out += ")"
#         return out
#     elif ast in enums.ValuesToString:
#         return enums.ValuesToString[ast]
#     elif isinstance(ast, ldambda.Lambda):
#         return f"({enums.ValuesToString[enums.SF.LAMBDA]} {show_ast(ast.args)} {show_ast(ast.body)})"
#     elif isinstance(ast, ldambda.Dambda):
#         return f"({enums.ValuesToString[enums.SF.DAMBDA]} {show_ast(ast.args)} {show_ast(ast.body)})"
#     # elif isinstance(ast, ldambda.Racro):
#     #     return f"({enums.ValuesToString[enums.SF.RACRO]} {show_ast(ast.args)} {show_ast(ast.body)})"

#     return str(ast)


def equal(a, b):
    if lst.is_cons_list(a) and lst.is_cons_list(b):
        if lst.is_nil(a):
            return lst.is_nil(b)
        elif lst.is_nil(b):
            return lst.is_nil(a)

        return equal(lst.car(a), lst.car(b)) and equal(lst.cdr(a), lst.cdr(b))
    elif symbol.is_symbol(a) and symbol.is_symbol(b):
        return symbol.name(a) == symbol.name(b)
    else:
        return False if not (type(a) is type(b)) else a == b

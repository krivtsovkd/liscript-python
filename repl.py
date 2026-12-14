import parser
import show
import eval
import readline
import env
import settings


def read_file(filename):
    try:
        with open(filename, "r") as file:
            return file.read(), True
    except FileNotFoundError:
        return f"file not found: {filename}", False


def read(e):
    cmd = input("i>>> " if settings.settings.eval_iter else "r>>> ")

    if len(cmd) == 0 or cmd[0] != ':':
        return cmd, False

    if cmd[1] == 'l':
        filename = cmd[3:]
        return read_file(filename)

    if cmd[1] == 's':
        if cmd[3:] == "ei":
            settings.settings.eval_iter = not settings.settings.eval_iter
        return "()", False

    return "command not found", False


def evaluate(text, e, is_file):
    text = parser.strip_left(text)
    out = None

    # "(defn f (x) (print x) x)"
    while text:
        x = ()
        try:
            x, text = parser.parse(text)
            # ast: (defn f (x) (print x) x)
            if eval.has_laziness(x):
                print("AAAAAAAAAAAAAAAAAA")

            text = parser.strip_left(text)
        except ValueError as err:
            print("Parser Error:", err)
            break

        try:
            x = eval.macroexpand(x)
            eval.strictify(x)  # TODO test if нужно
            # ast: (def f (lambda (x) (do (print x) x)))
            # if eval.has_laziness(x):
            #     print("AAAAAAAAAAAAAAAAAA 2 (after macroexpand)")

            # print("macroexpand:")
            # print(show.show_ast(x))
            if settings.settings.eval_iter:
                # max_stack_size = [1]
                x = eval.eval_iter(x, env.runtime_env)
                # print(max_stack_size[0])
            else:
                x = eval.eval(x, env.runtime_env, False)
            out = show.show_ast(x)
            if not is_file:
                print(out)
        except ValueError as err:
            print("Eval Error:", err)

    if is_file and not (out is None):
        print(out)

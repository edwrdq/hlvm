This is the plan for HLVM. things here are not real yet. if it's in here and not in `SPEC.md`, it does not exist, do not try it.

when a feature ships, it moves into `SPEC.md` and gets a ✅ here.

## Roadmap

 - [x] lexer v0.1
 - [x] parser(IR directly no AST)
 - [ ] `--emit-ir`
 - [x] runtime + AOT (After-Of-Time) codegen for x86-64 Linux
 - [x] **v0.1 ship: `print("hello")!` compiles and runs**
 - [ ] variables
    - [ ] reassign (v1)
    - [ ] edit for `const var` (v2)
    - [ ] `const const const` (??? dont ask)
 - [ ] **multiple stacks** (see below)
 - [ ] user defined functions (big hassle)
 - [ ] arithmetic (not discovered yet)
 - [ ] `--no-leaks`
 - [ ] `--ACTUALLY-no-leaks` (soon . soon)
 - [ ] optimization flags `-O3`, `-O4`, `+O1`
 - [ ] booleans (1.5 bits: `true`, `false`, `maybe`)
 - [ ] `--actually-maybe`

## Multiple Stacks (draft)

one stack is for cowards. GoM-H gets as many named stacks as you want, you push stuff on and pop stuff off.

### Syntax

no new tokens needed. commas are not reserved, so `plates,` would be an identifier. **arguments are separated by whitespace**.

```text
    stack plates!
    push(plates "hi")!
    push(plates x)!
    pop(plates)!
    var var top = pop(plates)!
    print(peek(plates))!!
```

 - `stack name!` declares a new empty stack. have as many as you want.
 - `push(name value)!` puts a value on top. value can be a string or a variable. values are strings because v1 values are strings.
 - `pop(name)` takes the top value off and gives it back. used alone as a statement, the value gets thrown away.
 - `peek(name)` gives the top value without taking it off.
 - `print(pop(plates))!!` prints it bold. this needs nested calls, so the parser has to handle them.

### Pushing a stack onto a stack

`push(a b)!` where `b` is a stack flips `b` like a pancake and lands it on top of `a`. it ends up upside down: the top of `b` is now at the bottom of the pancake, and the bottom of `b` is the new top of `a`.

```text
    before          push(a b)!

    a: ["a2", "a1"]               (top first)
    b: ["b3", "b2", "b1"]

    after

    a: ["b1", "b2", "b3", "a2", "a1"]
    b: []
```

 - `b` is empty after, because the pancake is not in the pan anymore
 - same thing as popping everything off `b` and pushing it onto `a` one by one
 - the values land on `a` as normal values, so `pop(a)` gives a string and not a stack

### Mutability

 - `stack` is fully unlocked
 - `const stack` cannot be pushed to or popped from after it's declared. it is useless. it projects confidence.

### Errors

 - pop or peek on an empty stack: `nothing here. like my fridge`
 - stack that doesnt exist: `what???` (same as undefined variable)
 - declaring a stack twice: `stop talking over me`
 - `=` glued to anything still gets the pepper spray

### Debug

with `?` the usual `[debug] line N: <source>` is printed, plus the stack contents, top first:

```text
    [debug] line 3: push(plates "hi")?
    [debug] plates: ["hi", "a"]
```

### Reserved names

`stack`, `push`, `pop`, `peek` become built ins, so they are reserved like `print`. you know the donation policy.

### Runtime notes (for future me)

 - each stack is a growable array of string pointers
 - stacks live in the same symbol table as variables, so a stack and a variable can't share a name
 - leaks by default, see Memory in `SPEC.md`
 - no size limit. HLVM does not care about your RAM.

### Open questions

 - is a stack a kind of variable (`var var stack s!`) or its own thing (`stack s!`)?
 - i take that back!

### Decided

 - stacks work like a normal stack in any other language: last in, first out
 - you can push a stack onto another stack, and the one being pushed flips
 - no size limit. ever.
 - no fixed number of stacks: a program makes as many as it declares
 - stacks are not variables. `stack s!` declares one, `const stack s!` declares a useless one. no `var var stack`.

## 1.5 bit booleans (draft)

bitmask 2 booleans together, memory efficiency is a thing of the past 

## --actually-maybe (draft)

uses IBM's free 10 minutes of quantum compute to determine what a `maybe` is .

 - reads the IBM quantum api key from an env var, prompts for it if missing 
 - a helper does the `curl` request 
 - we use quantum computers to see what the maybe is (as stated). 
 - first quantum compiler trust* 

* quantum compiler = compiler that uses quantum computer to decide bool values
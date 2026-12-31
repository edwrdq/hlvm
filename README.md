# HLVM

high level virtual machine . compiler for gulf of mexico (used to be dreamberd), written in raw x86-64 nasm, no libc. 

```text 
var var name = "eddy"! 
print(name)! 
print("hi")! <3
``` 

``` text 
eddy 
hi 
i love you too <333
``` 

## run it 

needs x86-64 linux, if not then get off, nasm and ld 

```
make hlvm 
./hlvm.sh yourfile.gom
``` 

## works so far 

- `print`, with `!!` for bold 
- variables, const rules 
- pepper spray if your `=` touches anything 
- stacks: declare, push, peek 

`SPEC.md` is whats real (when i remember to update), `PLAN.md` is what isnt yet . docs are a privilege. 
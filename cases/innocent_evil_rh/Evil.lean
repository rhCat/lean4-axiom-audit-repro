module
set_option linter.defProp false
public unsafe def ubad : False := ubad
#guard_msgs(drop error) in
@[expose] public def mk2._boxed : False := ubad

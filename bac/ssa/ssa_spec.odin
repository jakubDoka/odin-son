package bac_ssa

import bac ".."

_ :: bac

SPEC_NOT_PRESENT :: (#load("node_specs.odin", string) or_else "") == ""

Scope :: struct #align (4) {
	done: bool,
}

Mem_Scaffold :: struct {
	id: u32,
}

when SPEC_NOT_PRESENT {
	@(rodata)
	SPEC := bac.Node_Spec{}

	inherit_idx_of :: proc($T: typeid) -> u8 {return 0}

	Node_Type :: enum u16 {
		Scope,
		Lazy_Phi,
		Mem_Scaffold,
	}

	add_lazy_phi :: proc(
		prc: ^bac.Proc,
		name: string,
		dt: bac.Node_Datatype,
		region: Node_ID,
		lhs: Node_ID,
	) -> Node_ID {return 0}

	add_scope :: proc(
		prc: ^bac.Proc,
		name: string,
		cfg: Node_ID,
	) -> Node_ID {return 0}

	add_mem_scaffold :: proc(
		prc: ^bac.Proc,
		name: string,
		prev: Node_ID,
		direct_to: Node_ID,
		id: u32,
	) -> Node_ID {return 0}

	add_dead :: proc(prc: ^bac.Proc, name: string) -> Node_ID {return 0}
}

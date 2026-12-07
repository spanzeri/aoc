
precompute :: () {
    Lines := read_all_file_lines("data/input07.txt");

    add_instruction :: (Name: string, Instr: instruction) {
        Entries, _ := find_or_add(*Instructions, Name);
        array_add(Entries, Instr);
    }

    for Lines {
        Name, Instr := parse_instruction(it);
        add_instruction(Name, Instr);

        if Instr.Kind == .OFFSET {
            add_instruction(Instr.Var[0], { Kind = .OFFSET, Var = .[ Name ], Coords = -Instr.Coords });
        }
    }

    // // add implicit
    // for Opts, Name: *Instructions {
    //     for I: 0..Opts.count - 2 {
    //         if Opts[I].Kind != .BETWEEN continue;
    //         print("Looking to simplify: %\n", Name);
    //         for J: I + 1.. Opts.count - 1 {
    //             if Opts[J].Kind != .BETWEEN continue;
    //
    //             if Opts[I].Var[0] == Opts[J].Var[0] {
    //                 E0, _ := find_or_add(*Instructions, Opts[I].Var[1]);
    //                 E1, _ := find_or_add(*Instructions, Opts[J].Var[1]);
    //                 array_add(E0, { Kind = .OFFSET, Var = .[Opts[I].Var[1], {}], Coords = {0, 0}});
    //                 array_add(E1, { Kind = .OFFSET, Var = .[Opts[J].Var[1], {}], Coords = {0, 0}});
    //                 print("Adding indirect offset: % - %\n", Opts[I].Var[1], Opts[J].Var[1]);
    //             }
    //             else if Opts[I].Var[1] == Opts[J].Var[1] {
    //                 E0, _ := find_or_add(*Instructions, Opts[I].Var[0]);
    //                 E1, _ := find_or_add(*Instructions, Opts[J].Var[0]);
    //                 array_add(E0, { Kind = .OFFSET, Var = .[Opts[I].Var[0], {}], Coords = {0, 0}});
    //                 array_add(E1, { Kind = .OFFSET, Var = .[Opts[J].Var[0], {}], Coords = {0, 0}});
    //                 print("Adding indirect offset: % - %\n", Opts[I].Var[0], Opts[J].Var[0]);
    //             }
    //         }
    //
    //     }
    // }
}

solution1 :: () {
    Coords := solve_instruction("SHOVEL", *Instructions);
    print("Day 07 - Solution 1: %,%\n", Coords.X, Coords.Y);
}

solution2 :: () {
    Coords := solve_instruction("X", *Instructions);
    print("Day 07 - Solution 2: %,%\n", Coords.X, Coords.Y);
}

Instructions: Table(string, [..]instruction);

instruction :: struct {
    Kind: enum { LOCATION; OFFSET; BETWEEN; };
    Var: [2]string;
    Coords: ivec2;
}

InProgess: Table(string, void);

solve_instruction :: (Name: string, Instrs: *Table(string, [..]instruction)) -> ivec2 {
    // print("% SOLVING\n", Name);
    InstrOptions := table_find_pointer(Instrs, Name);

    Void: void;
    table_add(*InProgess, Name, Void);

    Instr: *instruction;
    if InstrOptions {
        for *InstrOptions.* {
            if it.Kind == .OFFSET && table_contains(*InProgess, it.Var[0]) continue;
            if it.Kind == .BETWEEN && (table_contains(*InProgess, it.Var[0]) || table_contains(*InProgess, it.Var[1])) continue;

            Instr = it;
        }
    }

    if !Instr {
        assert(false);
        return solve_instruction_indirect(Name, Instrs);
    }

    if Instr.Kind == {
        case .LOCATION;

        case .OFFSET;
            OtherCoords := solve_instruction(Instr.Var[0], Instrs);
            Instr.Kind = .LOCATION;
            Instr.Coords = OtherCoords + Instr.Coords;

        case .BETWEEN;
            C0 := solve_instruction(Instr.Var[0], Instrs);
            C1 := solve_instruction(Instr.Var[1], Instrs);
            Instr.Kind = .LOCATION;
            Instr.Coords = (C0 + C1) / 2;
    }

    table_remove(*InProgess, Name);

    assert(Instr.Kind == .LOCATION);
    return Instr.Coords;
}

solve_instruction_indirect :: (Name: string, Instrs: *Table(string, [..]instruction)) -> ivec2 {
    print("% SOLVING INDIRECT\n", Name);
    for IOpts, IName: *Instrs.* {
        for 0..IOpts.count - 1 {
            I := *IOpts[it];
            
            // if I.Solving == true continue;

            if I.Kind == .OFFSET && I.Var[0] == Name {
                // I.Solving = true;
                Coords := solve_instruction(IName, Instrs) + I.Coords;
                // I.Solving = false;
                Entry, _ := find_or_add(Instrs, Name);
                array_add(Entry, .{ Kind = .LOCATION, Coords = Coords });
                return Coords;
            }
            else if I.Kind == .BETWEEN && (I.Var[0] == Name || I.Var[1] == Name) {
                // I.Solving = true;
                Coords0 := solve_instruction(IName, Instrs);
                Coords1 := solve_instruction(ifx I.Var[0] == Name then I.Var[1] else I.Var[0], Instrs);
                // I.Solving = false;

                Coords := Coords0 * 2 - Coords1;

                Entry, _ := find_or_add(Instrs, Name);
                array_add(Entry, .{ Kind = .LOCATION, Coords = Coords });
                return Coords;
            }
        }
    }

    assert(false);
    return .{};
}

parse_instruction :: (Line: string) -> string, instruction {
    Found, Name, Rest := split_from_left(Line, " ");
    assert(Found);

    Res: instruction;

    if begins_with(Rest, "is at ") {
        advance(*Rest, "is at ".count);
        Res.Kind = .LOCATION;
        Ok, XS, YS := split_from_left(Rest, ",");
        assert(Ok);
        Res.Coords.X, Ok = string_to_int(XS);
        assert(Ok);
        Res.Coords.Y, Ok = string_to_int(YS);
        assert(Ok);
    }
    else if begins_with(Rest, "is between ") {
        advance(*Rest, "is between ".count);
        Res.Kind = .BETWEEN;
        Ok, Var0, Var1 := split_from_left(Rest, " and ");
        assert(Ok);
        Res.Var[0] = Var0;
        Res.Var[1] = Var1;
    }
    else {
        assert(begins_with(Rest, "is "));
        advance(*Rest, "is ".count);
        Res.Kind = .OFFSET;
        PartsOk, Offset, Var := split_from_left(Rest, " from ");
        assert(PartsOk);
        Res.Var[0] = Var;

        Ok, XS, YS := split_from_left(Offset, ",");
        assert(Ok);
        Res.Coords.X, Ok = string_to_int(XS);
        assert(Ok);
        Res.Coords.Y, Ok = string_to_int(YS);
        assert(Ok);
    }

    return Name, Res;
}

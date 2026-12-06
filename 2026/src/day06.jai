
precompute :: () {
    Grid, Side = build_grid();
}

solution1 :: () {
    print("Day 06 - Solution 1: %\n", Grid[index(Side / 2, Side / 2, Side)].Id);
}

solution2 :: () {
    // Grid, Side := build_grid();
    // defer array_free(Grid);

    find_coords :: (Grid: []light, Side: int, Id: int) -> X: int, Y: int {
        for Y: 0..Side - 1 {
            for X: 0..Side - 1 {
                if Grid[index(X, Y, Side)].Id == Id return X, Y;
            }
        }
        assert(false);
        return 0, 0;
    }

    check_grid :: (Grid: []light, Side: int) -> bool, X: int, Y: int {
        X, Y := find_coords(Grid, Side, 1);
        OffX := 47 - X;
        OffY := 30 - Y;

        // print("Checking\n");
        // print_grid(Grid, Side);

        check :: (Grid: []light, Side: int, X: int, Y: int, Id: int) -> bool {
            if X < 0 || X >= Side return false;
            if Y < 0 || Y >= Side return false;
            return Grid[index(X, Y, Side)].Id == Id;
        }

        if !check(Grid, Side, 29 - OffX, 59 - OffY, 2) return false, 0, 0;
        if !check(Grid, Side, 56 - OffX, 35 - OffY, 3) return false, 0, 0;

        return true, OffX, OffY;
    }

    find_orientation :: (Grid: []light, Side: int) -> bool, X: int, Y: int {
        Ok: bool;
        X, Y: int;
        Ok, X, Y = check_grid(Grid, Side); if Ok return true, X, Y;

        flip_x(Grid, Side);
        Ok, X, Y = check_grid(Grid, Side); if Ok return true, X, Y;

        flip_y(Grid, Side);
        Ok, X, Y = check_grid(Grid, Side); if Ok return true, X, Y;

        flip_x(Grid, Side);
        Ok, X, Y = check_grid(Grid, Side); if Ok return true, X, Y;
        flip_y(Grid, Side);

        transpose(Grid, Side);
        Ok, X, Y = check_grid(Grid, Side); if Ok return true, X, Y;

        flip_x(Grid, Side);
        Ok, X, Y = check_grid(Grid, Side); if Ok return true, X, Y;

        flip_y(Grid, Side);
        Ok, X, Y = check_grid(Grid, Side); if Ok return true, X, Y;

        flip_x(Grid, Side);
        Ok, X, Y = check_grid(Grid, Side); if Ok return true, X, Y;

        return false, 0, 0;
    }

    Found, OffX, OffY := find_orientation(Grid, Side);
    assert(Found);
    X, Y := find_coords(Grid, Side, 2026);

    print("Day 06 - Solution 2: %,%\n", X + OffX, Y + OffY);
}

index :: (X: int, Y: int, Side: int) -> int {
    return X + Y * Side;
}

build_grid :: () -> []light, int {
    Lights := parse_input();
    Side := cast(int)sqrt(cast(float)Lights.count);

    CornerId: int;
    for Lights {
        if it.Connected.count == 2 {
            CornerId = it.Id;
            break;
        }
    }

    Grid := NewArray(Side * Side, light);

    _, Grid[index(0, 0, Side)] = table_remove(*Lights, CornerId);
    for I: 1..Side - 1 {
        Prev := Grid[index(I - 1, 0, Side)];
        for Conn: Prev.Connected {
            E := table_find_pointer(*Lights, Conn);
            if E != null && E.Connected.count <= 3 {
                _, Grid[index(I, 0, Side)] = table_remove(*Lights, E.Id);
                break Conn;
            }
            
        }
    }
    for I: 1..Side - 1 {
        Prev := Grid[index(0, I - 1, Side)];
        for Conn: Prev.Connected {
            E := table_find_pointer(*Lights, Conn);
            if E != null && E.Connected.count <= 3 {
                _, Grid[index(0, I, Side)] = table_remove(*Lights, E.Id);
                break Conn;
            }
            
        }
    }

    for Y: 1..Side-1 {
        for X: 1..Side-1 {
            PrevY := Grid[index(X, Y - 1, Side)];
            PrevX := Grid[index(X - 1, Y, Side)];

            for Conn: PrevY.Connected {
                E := table_find_pointer(*Lights, Conn);
                if E != null {
                    Found, _ := array_find(E.Connected, PrevX.Id);
                    if Found {
                        _, Grid[index(X, Y, Side)] = table_remove(*Lights, E.Id);
                    }
                }
            }
        }
    }

    // print_grid(Grid, Side);

    return Grid, Side;
}

print_grid :: (Grid: []light, Side: int) {
    Index := 0;
    while Index < Grid.count {
        for 0..Side - 1 {
            if it != Side - 1 {
                print("% ", Grid[Index + it].Id);
            } else {
                print("%\n", Grid[Index + it].Id);
            }
        }
        Index += Side;
    }
}

Grid: []light;
Side: int;


flip_x :: (Grid: []light, Side: int) {
    for Y: 0..Side - 1 {
        for X: 0..(Side / 2) - 1 {
            I0 := index(X, Y, Side);
            I1 := index(Side - X - 1, Y, Side);
            Grid[I0], Grid[I1] = Grid[I1], Grid[I0];
        }
    }
}

flip_y :: (Grid: []light, Side: int) {
    for X: 0..Side - 1 {
        for Y: 0..(Side / 2) - 1 {
            I0 := index(X, Y, Side);
            I1 := index(X, Side - Y - 1, Side);
            Grid[I0], Grid[I1] = Grid[I1], Grid[I0];
        }
    }
}

transpose :: (Grid: []light, Side: int) {
    for Y: 0..Side - 1 {
        for X: 0..Y-1 {
            I0 := index(X, Y, Side);
            I1 := index(Y, X, Side);
            Grid[I0], Grid[I1] = Grid[I1], Grid[I0];
        }
    }
}

light :: struct {
    Id: int;
    Connected: [..]int;
}

parse_input :: () -> Table(int, light) {
    Lines := read_all_file_lines("data/input06.txt");
    Res: Table(int, light);

    for Lines {
        L := parse_light(it);
        table_add(*Res, L.Id, L);
    }

    for Light: Res {
        for C: Light.Connected {
            L := table_find_pointer(*Res, C);
            if L == null {
                L = table_add(*Res, C, { Id = C });
            }
            assert(L != null);
            array_add_if_unique(*L.Connected, Light.Id);
        }
    }

    return Res;
}

parse_light :: (Line: string) -> light {
    Id, Conn := parse_int(Line);
    assert(Id > 0);
    Conn = expect(Conn, #char"-");

    Connected: [..]int;

    while true {
        CL: int;
        CL, Conn = parse_int(Conn);
        array_add(*Connected, CL);
        if !match(*Conn, ",") break;
    }

    return .{ Id = Id, Connected = Connected };
}

table_get :: (T: *Table, Key: T.key_type) -> *T.Value_Type {
    E := table_find_pointer(*T, Key);
    assert(E != null);
    return E;
}

Seed: string;
Start := 0;
Length := 0;

precompute :: () {
    Lines := read_all_file_lines("data/input08.txt");
    assert(Lines.count == 3);
    Seed = expect(Lines[0], "Seed: ");
    Start, _ = parse_int(expect(Lines[1], "Password start: "));
    Length, _ = parse_int(expect(Lines[2], "Password length: "));
}

solution1 :: () {
    step :: (P: string, N: int) -> string {
        SB: String_Builder;
        append(*SB, P);
        for I: 0..N-1 {
            append(*SB, P[2 * N - 2 - I]);
        }
        free(P);
        return builder_to_string(*SB, do_reset = true);
    }

    Pwd := copy_string(Seed);
    defer free(Pwd);
    Step := 1;
    while Pwd.count < Start + Length {
        Pwd = step(Pwd, Step);
        Step += 1;
    }

    print("Day 08 - Solution 1: %\n", slice(Pwd, Start - 1, Length));
}

triangular :: (N: int) -> int {
    return N * (N + 1) / 2;
}

inverse_triangular :: (N: int) -> int {
    return cast(int)ceil((sqrt(1 + 8 * cast(float64)N) - 1) / 2);
}

find_letter :: (Pos: int) -> u8 {
    while Pos >= Seed.count {
        D := Pos - Seed.count;
        N := inverse_triangular(D);
        while triangular(N) <= D { N += 1; }
        while triangular(N - 1) > D { N -= 1; }

        J := Pos - (Seed.count + triangular(N - 1));
        Pos = 2 * N - 2 - J;
    }

    return Seed[Pos];
}

make_string :: (N: int) -> string {
    S := N + Start - 1;
    SB: String_Builder;
    for I: 0..Length - 1 {
        append(*SB, find_letter(S + I));
    }
    return builder_to_string(*SB, do_reset = true);
}

solution2 :: () {
    Res := make_string(100_000_000_000_000);
    print("Day 08 - Solution 2: %\n", Res);
}


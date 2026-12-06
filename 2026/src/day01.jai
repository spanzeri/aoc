precompute :: () {
}

solution1 :: () {
    Lines := read_all_file_lines("data/input01.txt");

    entry :: struct {
        Id, Count: int;
    }

    Ids: [1000]entry;

    for Lines {
        Id, Ok, _ := string_to_int(it);
        if Ok {
            Ids[Id].Id = Id;
            Ids[Id].Count += 1;
        }
    }

    Entries := quick_sort(Ids, (A: entry, B: entry) -> s32 {
        if A.Count > B.Count return -1;
        if A.Count < B.Count return  1;
        return 0;
    });

    Result := Entries[0].Id * Entries[1].Id * Entries[2].Id;

    print("Day 01 - Solution 1: %\n", Result);
}

solution2 :: () {
    Lines := read_all_file_lines("data/input01.txt");

    entry :: struct {
        Id, Count: int;
    }

    Ids: [1000]entry;

    for Lines {
        Id, Ok, _ := string_to_int(it);
        if Ok {
            Ids[Id].Id = Id;
            Ids[Id].Count += 1;
        }
    }

    Entries := quick_sort(Ids, (A: entry, B: entry) -> s32 {
        if A.Count == 0 && B.Count > 0 return  1;
        if B.Count == 0 && A.Count > 0 return -1;
        if A.Count < B.Count return -1;
        if A.Count > B.Count return  1;
        return 0;
    });

    Result := Entries[0].Id * Entries[1].Id * Entries[2].Id;

    print("Day 01 - Solution 2: %\n", Result);
}


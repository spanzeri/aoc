main :: () {
    scoped_timer("TOTAL");
    {
        scoped_timer("PRECOMPUTE");
        precompute();
    }

    {
        scoped_timer("PART 1");
        solution1();
    }

    {
        scoped_timer("PART 2");
        solution2();
    }
}

read_all_file_lines :: (FileName: string) -> []string {
    Content, FileOk := read_entire_file(FileName);
    assert(FileOk);

    Result := split(Content, "\n");
    if Result[Result.count - 1] == "" {
        return array_view(Result, 0, Result.count - 1);
    }
    return Result;
}

read_one_line_file :: (FileName: string) -> string {
    Content, Ok := read_entire_file(FileName);
    assert(Ok);

    if Content[Content.count - 1] == "\n" { Content = slice(Content, 0, Content.count - 1); }
    return Content;
}

ivec2 :: struct {
    X, Y: int;
}

operator + :: inline (A: ivec2, B: ivec2) -> ivec2 { return { A.X + B.X, A.Y + B.Y }; }
operator - :: inline (A: ivec2, B: ivec2) -> ivec2 { return { A.X - B.X, A.Y - B.Y }; }
operator - :: inline (A: ivec2) -> ivec2 { return { -A.X, -A.Y }; }
operator * :: inline (A: ivec2, V: int) -> ivec2 #symmetric { return { A.X * V, A.Y * V }; }
operator / :: inline (A: ivec2, V: int) -> ivec2 { return { A.X / V, A.Y / V }; }
operator == :: inline (A: ivec2, B: ivec2) -> bool { return A.X == B.X && A.Y == B.Y; }

scoped_timer :: (Event: string, S := #scope_caller) #expand {
    Start := current_time_monotonic();
    defer,scope(S) {
        ElapsedNS, Ok := to_nanoseconds(current_time_monotonic() - Start);
        print("[%] took: %ms\n", Event, FormatFloat.{ value = ElapsedNS * 1.0e-6, trailing_width = 3 });
    }
}

copy_string_to_buffer :: (Buff: []u8, S: string) -> string {
    assert(Buff.count >= S.count);
    memcpy(Buff.data, S.data, S.count);
    return string.{S.count, Buff.data};
}

expect :: inline (S: string, A: string) -> string {
    assert(begins_with(S, A));
    return .{ data = S.data + A.count, count = S.count - A.count };
}

expect :: inline (S: string, A: u8) -> string {
    assert(S.count >= 1 && S[0] == A);
    return .{ data = S.data + 1, count = S.count - 1 };
}

match :: inline (S: *string, A: string) -> bool {
    if begins_with(S.*, A) {
        advance(S, A.count);
        return true;
    }
    return false;
}

match :: inline (S: *string, A: u8) -> bool {
    if S.count >= 1 && S.*[0] == A {
        advance(S, 1);
        return true;
    }
    return false;
}

parse_int :: inline (S: string) -> int, string {
    Val, Ok, Rem := string_to_int(S);
    assert(Ok);
    return Val, Rem;
}

table_maybe_add :: (T: *Table, K: T.Key_Type, V: T.Value_Type) -> *T.Value_Type {
    E := table_find_pointer(T, K);
    if E == null {
        return table_add(T, K, V);
    }
    return E;
}

#import "Basic";
#import "File";
#import "String";
#import "Sort";
#import "File";
#import "Math";
#import "Hash_Table";

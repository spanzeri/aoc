DAY_NUM :: 4;
OUTPUT_DIR :: "bin";

#run {
    set_build_options_dc(.{do_output = false});

    Args := get_build_options().compile_time_command_line;

    Run := array_find(Args, "-run");
    Release := array_find(Args, "-release");

    CpuTarget := CPU;
    OsTarget  := OS;

    log("Compiling for: % %", OsTarget, CpuTarget);

    W := compiler_create_workspace("Target workspace");

    Options := get_build_options(W);
    copy_commonly_propagated_fields(get_build_options(), *Options);
    Options.cpu_target = CpuTarget;
    Options.os_target = OsTarget;
    if Release {
        Options.backend = .LLVM;
        set_optimization(*Options, .OPTIMIZED);
    }
    else {
        Options.backend = .X64;
        set_optimization(*Options, .DEBUG);
    }

    DayNumStr := tprint("%", formatInt(DAY_NUM, minimum_digits = 2, padding = #char "0"));
    DAY_NAME  := tprint("day%", DayNumStr);
    DaySrc    := tprint("src/%.jai", DAY_NAME);
    DayTitle  := tprint("Day %", DayNumStr);

    make_directory_if_it_does_not_exist(OUTPUT_DIR);
    Options.output_executable_name = DAY_NAME;
    Options.output_path = OUTPUT_DIR;

    if !file_exists(DaySrc) {
        write_entire_file(DaySrc, tprint(TEMPLATE, DayTitle, DayTitle));
    }

    set_build_options(Options, W);
    add_build_file("src/common.jai", W);
    add_build_file(DaySrc, W);
}

TEMPLATE :: #string,\% DONE
solution1 :: () {
    scoped_timer();
    print("% - Solution 1: \%\n", 0);
}

solution2 :: () {
    scoped_timer();
    print("% - Solution 2: \%\n", 0);
}

DONE;

#import "Basic";
#import "Compiler";
#import "File";
#import "File_Utilities";

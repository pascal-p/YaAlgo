#!/usr/bin/env julia
#=
Usage (from Stanford_Algos/Assignments):
  julia --project=. tools/check.jl <project> [options]
  julia --project=. tools/check.jl --all [options]

Options:
  -h, --help            Show this help message and exit
  --all                 Audit all project directories in Assignments/
  --orig                Target original Julia implementation (`<project>/julia_orig/`)
  --modern              Target modern Julia implementation (`<project>/julia/`)
  --fmt                 Format `.jl` files in-place via `JuliaFormatter`
  --no-fmt              Skip `JuliaFormatter` format check
  --jet                 Run static analysis via `JET.report_file`
  --no-test             Skip running tests
  --challenge           Include `*challenge*.jl` / `*perf*.jl` / `timing-*.jl` scripts
  --otests <file>       Run a single specific test file (e.g. `runtests_prim_heap.jl`)
  --timeout <secs>      Per-test-file timeout in seconds (default: 60)
=#

const USAGE = """
Usage (from Stanford_Algos/Assignments):
  julia --project=. tools/check.jl <project> [options]
  julia --project=. tools/check.jl --all [options]

Options:
  -h, --help            Show this help message and exit
  --all                 Audit all project directories in Assignments/
  --orig                Target original Julia implementation (`<project>/julia_orig/`)
  --modern              Target modern Julia implementation (`<project>/julia/`)
  --fmt                 Format `.jl` files in-place via `JuliaFormatter`
  --no-fmt              Skip `JuliaFormatter` format check
  --jet                 Run static analysis via `JET.report_file`
  --no-test             Skip running tests
  --challenge           Include `*challenge*.jl` / `*perf*.jl` / `timing-*.jl` scripts
  --otests <file>       Run a single specific test file (e.g. `runtests_prim_heap.jl`)
  --timeout <secs>      Per-test-file timeout in seconds (default: 60)

Examples:
  julia --project=. tools/check.jl 01-karatsuba-int-mult
  julia --project=. tools/check.jl 13-2-greedy-prim_mst --otests runtests_prim_heap.jl
  julia --project=. tools/check.jl --all --no-fmt
"""

const SKIP_DIRS = Set(["archive", "_src.BAK", "tools", "testfiles", "tests", "sum", "rust"])

function parse_args(args::Vector{String})
    all_projects = false
    target_mode = :auto
    fmt = false
    no_fmt = false
    jet = false
    test = true
    challenge = false
    otests = nothing
    timeout = 60.0
    pos = String[]

    i = 1
    while i <= length(args)
        a = args[i]
        if a == "-h" || a == "--help"
            print(USAGE)
            exit(0)
        elseif a == "--all"
            all_projects = true
        elseif a == "--orig"
            target_mode = :orig
        elseif a == "--modern"
            target_mode = :modern
        elseif a == "--fmt"
            fmt = true
        elseif a == "--no-fmt"
            no_fmt = true
        elseif a == "--jet"
            jet = true
        elseif a == "--no-test"
            test = false
        elseif a == "--challenge"
            challenge = true
        elseif a == "--otests"
            i < length(args) || error("Missing value for --otests")
            i += 1
            otests = args[i]
        elseif startswith(a, "--otests=")
            otests = split(a, "=", limit = 2)[2]
        elseif a == "--timeout"
            i < length(args) || error("Missing value for --timeout")
            i += 1
            timeout = parse(Float64, args[i])
        elseif startswith(a, "--timeout=")
            timeout = parse(Float64, split(a, "=", limit = 2)[2])
        elseif startswith(a, "-")
            error("Unknown option: $a\n\n$USAGE")
        else
            push!(pos, a)
        end
        i += 1
    end

    if !all_projects && isempty(pos)
        error("Missing <project> argument (or pass --all).\n\n$USAGE")
    end

    return (
        project = isempty(pos) ? nothing : pos[1],
        all_projects = all_projects,
        target_mode = target_mode,
        fmt = fmt,
        no_fmt = no_fmt,
        jet = jet,
        test = test,
        challenge = challenge,
        otests = otests,
        timeout = timeout,
    )
end

function list_projects(assign_root::String)::Vector{String}
    projs = String[]
    for name in sort(readdir(assign_root))
        p = joinpath(assign_root, name)
        if isdir(p) && !startswith(name, ".") && !(name in SKIP_DIRS) && occursin(r"^\d{2}-", name)
            push!(projs, name)
        end
    end
    return projs
end

function collect_jl_files(proj_dir::String)::Vector{String}
    files = String[]
    for (root, dirs, fnames) in walkdir(proj_dir)
        filter!(d -> !(d in SKIP_DIRS) && !startswith(d, ".") && !endswith(d, ".BAK"), dirs)
        for f in sort(fnames)
            !startswith(f, ".") &&
                !startswith(f, "#") &&
                endswith(f, ".jl") &&
                push!(files, joinpath(root, f))
        end
    end
    return files
end

function is_test_file(fname::String)::Bool
    return occursin(r"^(runtests?.*|.*_tests)\.jl$", fname)
end

function is_heavy_test(fname::String)::Bool
    low = lowercase(fname)
    return occursin("challenge", low) || occursin("perf", low) || occursin("timing", low)
end

function discover_test_files(
    proj_root::String,
    proj_dir::String;
    challenge::Bool,
    otests::Union{Nothing,String},
)::Tuple{Vector{String},Bool,String}
    shared_test_dir = joinpath(proj_root, "test")
    if !isnothing(otests)
        if isfile(otests)
            p = abspath(otests)
            is_shared = dirname(p) == shared_test_dir
            return ([p], is_shared, dirname(p))
        elseif isdir(shared_test_dir) && isfile(joinpath(shared_test_dir, otests))
            return ([joinpath(shared_test_dir, otests)], true, shared_test_dir)
        else
            p = joinpath(proj_dir, otests)
            isfile(p) || error("Missing test file: $p")
            return ([p], false, proj_dir)
        end
    end

    if isdir(shared_test_dir)
        shared_tests = String[]
        for f in sort(readdir(shared_test_dir))
            if is_test_file(f) && (challenge || !is_heavy_test(f))
                push!(shared_tests, joinpath(shared_test_dir, f))
            end
        end
        if !isempty(shared_tests)
            return (shared_tests, true, shared_test_dir)
        end
    end

    tests = String[]
    for f in sort(readdir(proj_dir))
        if is_test_file(f)
            if challenge || !is_heavy_test(f)
                push!(tests, joinpath(proj_dir, f))
            end
        end
    end
    return (tests, false, proj_dir)
end

function check_syntax(files::Vector{String}; quiet::Bool = false)::Bool
    !quiet && println("==> 1. Syntax check")
    ok = true
    for f in files
        try
            Meta.parseall(read(f, String); filename = f)
            !quiet && println("  OK: ", relpath(f))
        catch err
            ok = false
            println("  SYNTAX ERROR in ", relpath(f), ": ", err)
        end
    end
    return ok
end

function check_format(files::Vector{String}; overwrite::Bool, quiet::Bool = false)::Bool
    @eval using JuliaFormatter
    !quiet && println(
        overwrite ? "==> 2. Formatting in-place (JuliaFormatter)" :
        "==> 2. Format check (JuliaFormatter)",
    )
    all_formatted = true
    for f in files
        ok = @eval JuliaFormatter.format_file($f; overwrite = $overwrite, indent = 4)
        if !overwrite && !ok
            !quiet && println("  NEEDS FORMAT: ", relpath(f))
            all_formatted = false
        else
            !quiet && println("  OK: ", relpath(f))
        end
    end
    !quiet && !overwrite && !all_formatted && println("  Tip: re-run with --fmt to format in-place.")
    return all_formatted
end

function run_single_test_subprocess(
    assign_root::String,
    run_dir::String,
    test_file::String;
    extra_args::Vector{String} = String[],
    timeout::Float64,
    quiet::Bool = false,
)
    julia_exe = Base.julia_cmd()[1]
    color_flag = quiet ? "--color=no" : "--color=yes"
    cmd = Cmd(`$julia_exe $color_flag --project=$assign_root $test_file $extra_args`; dir = run_dir)
    out = Pipe()
    err = Pipe()
    proc = run(pipeline(cmd, stdout = out, stderr = err), wait = false)
    close(out.in)
    close(err.in)

    out_task = @async read(out, String)
    err_task = @async read(err, String)

    timed_out = false
    start_t = time()
    while process_running(proc)
        if time() - start_t > timeout
            timed_out = true
            try
                kill(proc)
            catch
            end
            break
        end
        sleep(0.05)
    end
    wait(proc)
    elapsed = round(time() - start_t; digits = 2)
    stdout_str = fetch(out_task)
    stderr_str = fetch(err_task)

    if !quiet
        !isempty(strip(stdout_str)) && print(stdout_str)
        !isempty(strip(stderr_str)) && print(stderr, stderr_str)
    end

    if timed_out
        !quiet && println("  TIMEOUT (", elapsed, "s): ", basename(test_file))
        return (status = :timeout, elapsed = elapsed, msg = "Timed out after $(timeout)s")
    elseif proc.exitcode == 0
        !quiet && println("  PASS (", elapsed, "s): ", basename(test_file))
        return (status = :pass, elapsed = elapsed, msg = "")
    else
        first_err = ""
        for line in split(stderr_str * "\n" * stdout_str, "\n")
            s = strip(line)
            if occursin("ERROR:", s) || occursin("Test Failed", s) || occursin("Error During Test", s)
                first_err = s
                break
            end
        end
        if isempty(first_err)
            lines = filter(!isempty, strip.(split(stderr_str * "\n" * stdout_str, "\n")))
            first_err = isempty(lines) ? "exitcode=$(proc.exitcode)" : lines[end]
        end
        !quiet && println("  FAIL (", elapsed, "s): ", basename(test_file), " -> ", first_err)
        return (status = :fail, elapsed = elapsed, msg = first_err)
    end
end

function resolve_target_dir(
    proj_dir::String,
    target_mode::Symbol,
)::Tuple{Union{Nothing,String},Symbol}
    if target_mode == :orig
        d = joinpath(proj_dir, "julia_orig")
        return (isdir(d) ? d : nothing, :orig)
    elseif target_mode == :modern
        d = joinpath(proj_dir, "julia")
        return (isdir(d) ? d : nothing, :modern)
    else
        d_mod = joinpath(proj_dir, "julia")
        isdir(d_mod) && return (d_mod, :modern)
        d_orig = joinpath(proj_dir, "julia_orig")
        isdir(d_orig) && return (d_orig, :orig)
        return (proj_dir, :legacy)
    end
end

function check_project(assign_root::String, proj_name::String, opts; quiet::Bool = false)
    proj_root = isdir(proj_name) ? abspath(proj_name) : joinpath(assign_root, proj_name)
    isdir(proj_root) || error("Project directory not found: $proj_root")

    proj_dir, effective_mode = resolve_target_dir(proj_root, opts.target_mode)
    if isnothing(proj_dir)
        return (project = basename(proj_root), syntax = true, fmt = true, passed = 0, failed = 0, timeout = 0, details = ["No $(opts.target_mode) directory"])
    end

    src_files = collect_jl_files(proj_dir)
    shared_test_dir = joinpath(proj_root, "test")
    shared_test_files = isdir(shared_test_dir) ? collect_jl_files(shared_test_dir) : String[]
    all_files = vcat(src_files, shared_test_files)

    if isempty(all_files)
        return (project = basename(proj_root), syntax = false, fmt = true, passed = 0, failed = 0, timeout = 0, details = ["No .jl files"])
    end

    syn_ok = check_syntax(all_files; quiet = quiet)
    fmt_ok = opts.no_fmt ? true : check_format(all_files; overwrite = opts.fmt, quiet = quiet)

    if opts.jet
        !quiet && println("==> 3. Static analysis (JET)")
        @eval using JET
        for f in src_files
            if !is_test_file(basename(f))
                rep = @eval JET.report_file($f; toplevel_logger = nothing, ignored_modules = (Base,))
                if !quiet
                    println("  Checked: ", relpath(f))
                    Base.invokelatest(show, stdout, MIME("text/plain"), rep)
                    println()
                end
            end
        end
    end

    passed = 0
    failed = 0
    timeouts = 0
    details = String[]

    if opts.test
        test_files, is_shared, run_dir = discover_test_files(
            proj_root,
            proj_dir;
            challenge = opts.challenge,
            otests = opts.otests,
        )
        extra_args = if is_shared && effective_mode in (:orig, :modern)
            ["--$(effective_mode)"]
        else
            String[]
        end
        !quiet && println("==> 4. Running tests ($(length(test_files)) file(s), target=$(effective_mode))")
        for tf in test_files
            res = run_single_test_subprocess(
                assign_root,
                run_dir,
                tf;
                extra_args = extra_args,
                timeout = opts.timeout,
                quiet = quiet,
            )
            if res.status == :pass
                passed += 1
            elseif res.status == :timeout
                timeouts += 1
                push!(details, "$(basename(tf)): TIMEOUT")
            else
                failed += 1
                push!(details, "$(basename(tf)): $(res.msg)")
            end
        end
    end

    return (
        project = basename(proj_root),
        syntax = syn_ok,
        fmt = fmt_ok,
        passed = passed,
        failed = failed,
        timeout = timeouts,
        details = details,
    )
end

function main()
    opts = parse_args(ARGS)
    assign_root = dirname(@__DIR__)

    if opts.all_projects
        projs = list_projects(assign_root)
        println("Auditing $(length(projs)) projects in $(assign_root)...")
        println()
        total_pass = 0
        total_fail = 0
        total_to = 0
        syn_fails = 0
        results = []

        for p in projs
            r = check_project(assign_root, p, opts; quiet = true)
            push!(results, r)
            total_pass += r.passed
            total_fail += r.failed
            total_to += r.timeout
            !r.syntax && (syn_fails += 1)
            status = !r.syntax ? "SYNTAX_ERR" :
                     (r.failed > 0 ? "FAIL" : (r.timeout > 0 ? "TIMEOUT" : (r.passed == 0 ? "NO_TESTS" : "PASS")))
            println(rpad(r.project, 38), " | ", rpad(status, 10), " | pass=", r.passed, " fail=", r.failed, " to=", r.timeout)
            for d in r.details
                println("    -> ", d)
            end
        end

        println("\n" * "="^76)
        println("SUMMARY: $(length(projs)) projects | syntax_errors=$syn_fails | test_files: pass=$total_pass, fail=$total_fail, timeout=$total_to")
        (syn_fails > 0 || total_fail > 0 || total_to > 0) && exit(1)
    else
        r = check_project(assign_root, opts.project, opts; quiet = false)
        (!r.syntax || r.failed > 0 || r.timeout > 0 || (!opts.no_fmt && !opts.fmt && !r.fmt)) && exit(1)
    end
end

main()

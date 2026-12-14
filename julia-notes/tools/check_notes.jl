#!/usr/bin/env julia
#=
Validation script for Stanford_Algos/julia-notes/.
Run from Stanford_Algos/:
  julia julia-notes/tools/check_notes.jl
=#

const NOTES_ROOT = dirname(@__DIR__)

function collect_html_ids(html::String)::Set{String}
    ids = Set{String}()
    for m in eachmatch(r"\bid=\"([^\"]+)\"", html)
        push!(ids, m.captures[1])
    end
    return ids
end

function collect_md_anchors(md::String)::Set{String}
    ids = Set{String}()
    for m in eachmatch(r"<a\s+id=\"([^\"]+)\"\s*>\s*</a>", md)
        push!(ids, m.captures[1])
    end
    return ids
end

function is_external_link(url::AbstractString)::Bool
    return startswith(url, "http://") ||
           startswith(url, "https://") ||
           startswith(url, "mailto:")
end

function check_file_pairs(errors::Vector{String})
    println("==> 1. Checking .md <-> .html pairing")
    required_pairs = [
        ("README.md", "index.html"),
        (joinpath("reference", "glossary.md"), joinpath("reference", "glossary.html")),
    ]
    for (md_rel, html_rel) in required_pairs
        md_p = joinpath(NOTES_ROOT, md_rel)
        html_p = joinpath(NOTES_ROOT, html_rel)
        isfile(md_p) || push!(errors, "Missing $md_rel")
        isfile(html_p) || push!(errors, "Missing $html_rel")
    end

    lessons_dir = joinpath(NOTES_ROOT, "lessons")
    if isdir(lessons_dir)
        entries = readdir(lessons_dir)
        md_stems = Set(splitext(f)[1] for f in entries if endswith(f, ".md"))
        html_stems = Set(splitext(f)[1] for f in entries if endswith(f, ".html"))
        for s in setdiff(md_stems, html_stems)
            push!(errors, "Lesson $s.md has no matching $s.html")
        end
        for s in setdiff(html_stems, md_stems)
            push!(errors, "Lesson $s.html has no matching $s.md")
        end
        println("  Checked $(length(union(md_stems, html_stems))) lesson pair(s)")
    end
end

function check_glossary_parity(errors::Vector{String})
    println("==> 2. Checking glossary anchor parity")
    md_path = joinpath(NOTES_ROOT, "reference", "glossary.md")
    html_path = joinpath(NOTES_ROOT, "reference", "glossary.html")
    md_ids = collect_md_anchors(read(md_path, String))
    html_text = read(html_path, String)
    html_h3_ids = Set(m.captures[1] for m in eachmatch(r"<h3\s+id=\"([^\"]+)\">", html_text))

    for id in sort!(collect(setdiff(md_ids, html_h3_ids)))
        push!(errors, "Glossary anchor #$id present in glossary.md but missing in glossary.html")
    end
    for id in sort!(collect(setdiff(html_h3_ids, md_ids)))
        push!(errors, "Glossary anchor #$id present in glossary.html but missing in glossary.md")
    end
    println("  Verified $(length(md_ids)) glossary term anchor(s)")
    return (md_ids, collect_html_ids(html_text))
end

function check_links(errors::Vector{String}, md_glossary_ids::Set{String}, html_glossary_ids::Set{String})
    println("==> 3. Checking relative links and anchors")
    checked = 0
    for (root, _, files) in walkdir(NOTES_ROOT)
        for f in sort(files)
            path = joinpath(root, f)
            if endswith(f, ".html")
                text = read(path, String)
                local_ids = collect_html_ids(text)
                for m in eachmatch(r"\b(?:href|src)=\"([^\"]+)\"", text)
                    url = m.captures[1]
                    is_external_link(url) && continue
                    checked += 1
                    if startswith(url, "#")
                        frag = url[2:end]
                        (frag in local_ids) ||
                            push!(errors, "$(relpath(path, NOTES_ROOT)): broken intra-page anchor #$frag")
                    else
                        parts = split(url, "#"; limit = 2)
                        target = normpath(joinpath(root, parts[1]))
                        if !isfile(target)
                            push!(errors, "$(relpath(path, NOTES_ROOT)): missing target $url")
                        elseif length(parts) == 2
                            frag = parts[2]
                            target_ids = endswith(target, "glossary.html") ? html_glossary_ids :
                                         collect_html_ids(read(target, String))
                            (frag in target_ids) ||
                                push!(errors, "$(relpath(path, NOTES_ROOT)): missing anchor #$frag in $(parts[1])")
                        end
                    end
                end
            elseif endswith(f, ".md")
                text = read(path, String)
                # Strip fenced code blocks before scanning markdown links
                stripped = replace(text, r"```[\s\S]*?```" => "")
                for m in eachmatch(r"\[[^\]]+\]\(([^)\s]+)\)", stripped)
                    url = m.captures[1]
                    is_external_link(url) && continue
                    checked += 1
                    if startswith(url, "#")
                        if endswith(path, "glossary.md")
                            frag = url[2:end]
                            (frag in md_glossary_ids) ||
                                push!(errors, "$(relpath(path, NOTES_ROOT)): broken glossary anchor #$frag")
                        end
                    else
                        parts = split(url, "#"; limit = 2)
                        if endswith(parts[1], ".html")
                            push!(errors, "$(relpath(path, NOTES_ROOT)): markdown file must not link to HTML target $url")
                            continue
                        end
                        target = normpath(joinpath(root, parts[1]))
                        if !isfile(target)
                            push!(errors, "$(relpath(path, NOTES_ROOT)): missing target $url")
                        elseif length(parts) == 2 && endswith(target, "glossary.md")
                            frag = parts[2]
                            (frag in md_glossary_ids) ||
                                push!(errors, "$(relpath(path, NOTES_ROOT)): missing anchor #$frag in $(parts[1])")
                        end
                    end
                end
            end
        end
    end
    println("  Verified $checked link(s) across .md and .html files")
end

function check_quizzes(errors::Vector{String})
    println("==> 4. Checking HTML quiz metadata")
    lessons_dir = joinpath(NOTES_ROOT, "lessons")
    isdir(lessons_dir) || return
    quiz_count = 0
    for f in sort(readdir(lessons_dir))
        endswith(f, ".html") || continue
        path = joinpath(lessons_dir, f)
        text = read(path, String)
        for m in eachmatch(r"id=\"quiz-(\d+)\"[^>]*data-correct=\"(\d+)\"", text)
            qid = parse(Int, m.captures[1])
            correct_idx = parse(Int, m.captures[2])
            quiz_count += 1
            if !occursin(Regex("\\b$(qid):\\s*\\["), text)
                push!(errors, "$f: quiz-$qid missing entry in window.EXPLANATIONS")
            end
            if !occursin("onclick=\"handleQuiz($qid, $correct_idx)\"", text)
                push!(errors, "$f: quiz-$qid data-correct=$correct_idx has no matching option button")
            end
        end
    end
    println("  Verified $quiz_count quiz question(s)")
end

function main()
    errors = String[]
    check_file_pairs(errors)
    md_ids, html_ids = check_glossary_parity(errors)
    check_links(errors, md_ids, html_ids)
    check_quizzes(errors)

    if isempty(errors)
        println("\nALL CHECKS PASSED.")
    else
        println("\nFAILED with $(length(errors)) error(s):")
        for e in errors
            println("  - ", e)
        end
        exit(1)
    end
end

main()

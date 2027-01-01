using Test
using XAIDissectViz

length(ARGS) == 1 && only(ARGS) in ("report", "visualization") ||
    error("Usage: julia --project=. test/smoke.jl report|visualization")

# Tiny, fabricated xai-dissect-shaped inputs: no checkpoints, private data,
# XAI_DISSECT_REPORTS, or external downloads are needed for either smoke test.
bundle = mktempdir() do dir
    write(
        joinpath(dir, "inventory.json"),
        """{"inferred":{"d_model":4,"n_experts":4,"n_blocks":2}}""",
    )
    write(
        joinpath(dir, "routing-report.json"),
        """{"candidate_tensors":[{"block_index":1,"block_slot":11,"shape":[4,4]}]}""",
    )
    write(
        joinpath(dir, "experts.json"),
        """{"blocks":[{"block_index":1,"experts":[{"expert_index":2,"tensors":[{"total_elements":16}]}]}]}""",
    )
    write(
        joinpath(dir, "stats.json"),
        """{"tensors":[{"block_index":1,"structural_name":"router","l2_norm":2.5}]}""",
    )
    write(
        joinpath(dir, "saaq-readiness.json"),
        """{"layer_readiness":[{"block_index":1,"max_risk_score":0.5,"routing_critical":true}]}""",
    )
    load_report_bundle(dir)
end

if only(ARGS) == "report"
    @testset "Report loader without a display" begin
        display_is_unset = !haskey(ENV, "DISPLAY")
        @test display_is_unset
        @test bundle.provenance == "real" # Loader provenance, not the fixture's origin.
        @test bundle.metadata["d_model"] == 4
        @test bundle.metadata["n_experts"] == 4
        @test bundle.metadata["n_blocks"] == 2
        router = only(bundle.routers)
        @test (router.block, router.slot, router.shape) == (2, 11, "4x4")
        expert = only(bundle.experts)
        @test (expert.block, expert.expert_id, expert.params) == (2, 3, 16)
        metric = only(bundle.tensor_metrics)
        @test (metric.name, metric.block, metric.norm) == ("router", 2, 2.5f0)
        readiness = only(bundle.saaq)
        @test (readiness.block, readiness.risk_score, readiness.status) ==
              (2, 0.5f0, "critical")
        @test all(id -> !(id.name in ("GLMakie", "CUDA")), keys(Base.loaded_modules))
    end
else
    import GLMakie
    @testset "Atmosphere renders with software OpenGL" begin
        try
            fig = launch_atmosphere(bundle; backend = CPUBackend())
            @test fig isa GLMakie.Figure
            mktempdir() do dir
                path = joinpath(dir, "atmosphere.png")
                GLMakie.save(path, fig; visible = false)
                @test filesize(path) > 8
                @test open(io -> read(io, 8), path) ==
                      UInt8[0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]
            end
            @test all(id -> id.name != "CUDA", keys(Base.loaded_modules))
        finally
            GLMakie.closeall()
        end
    end
end

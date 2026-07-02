# report.smk — 结果汇总规则

rule collect_results:
    input:
        ascat_seg=os.path.join(outdir, "ASCAT/{sample}/{sample}.segments.txt"),
        ascat_pur=os.path.join(outdir, "ASCAT/{sample}/{sample}_purity.txt"),
        ascat_hrd=os.path.join(outdir, "ASCAT/{sample}/{sample}_HRD.txt"),
        facets_seg=os.path.join(outdir, "FACETS/{sample}_segment.txt"),
        facets_pur=os.path.join(outdir, "FACETS/{sample}_purity.txt"),
        facets_hrd=os.path.join(outdir, "FACETS/{sample}_HRD.txt"),
        sequenza_seg=os.path.join(outdir, "Sequenza/{sample}/{sample}_segments.txt"),
        sequenza_sol=os.path.join(outdir, "Sequenza/{sample}/{sample}_alternative_solutions.txt"),
        sequenza_hrd=os.path.join(outdir, "Sequenza/{sample}/{sample}_HRD.txt"),
    output:
        summary=os.path.join(outdir, "{sample}_summary.txt"),
    shell:
        "Rscript workflow/scripts/collect_results.R {wildcards.sample} {outdir}"

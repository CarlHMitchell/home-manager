{...}: {
  # Local inference server: llama.cpp (ROCm build) serving the Swift
  # Qwen3.8-Flash-Next GGUF on the RX 7900 XT (20 GB), with MoE experts that
  # don't fit in VRAM held in system RAM.
  #
  # The ~84 GB of weights live outside the Nix store, in ~/models. Download:
  #   https://huggingface.co/ukisai/Swift-1.5-Qwen3.8-Flash-Next-GSQ-RCO-GGUF
  #
  # The unit has no [Install] section on purpose: the model takes ~80 GB of RAM
  # while loaded, so start it on demand:
  #   systemctl --user start llama-server     # first load takes a few minutes
  #   systemctl --user stop llama-server
  #   journalctl --user -u llama-server -f
  #
  # The model alias, port and context size are mirrored in pi.nix
  # (~/.pi/agent/models.json); keep the two in sync.
  flake.modules.homeManager.local-llm = {
    config,
    lib,
    pkgs,
    ...
  }: let
    llama-cpp = pkgs.llama-cpp-rocm;

    modelName = "swift-qwen3.8-flash-next";
    modelFile = "${config.home.homeDirectory}/models/swift-qwen3.8-flash-next-iq3_s/Swift-Qwen3.8-Flash-Next-GSQ-RCO-IQ3_S-00001-of-00002.gguf";
    port = 8080;
    contextSize = 65536;
  in {
    home.packages = [llama-cpp];

    systemd.user.services.llama-server = {
      Unit = {
        Description = "llama.cpp server (${modelName})";
        ConditionPathExists = modelFile;
      };
      Service = {
        ExecStart = lib.escapeShellArgs [
          (lib.getExe' llama-cpp "llama-server")
          "--model"
          modelFile # llama.cpp finds shard 2 itself
          "--alias"
          modelName
          "--host"
          "127.0.0.1"
          "--port"
          (toString port)
          "--jinja"
          "--ctx-size"
          (toString contextSize)
          "--parallel"
          "1"
          "--flash-attn"
          "on"
          "--cache-type-k"
          "q8_0"
          "--cache-type-v"
          "q8_0"
          # -ngl is deliberately unset: --fit then chooses how many layers and
          # expert tensors go to the GPU. The RX 7900 XT also drives the displays
          # (Plasma idles at ~1.6 GB and grows), and compute buffers grow at
          # runtime, so keep a generous reserve: too little causes kwin
          # framebuffer failures and visible glitches.
          "--fit"
          "on"
          "--fit-target"
          "6144"
          # Sampling settings from the model card.
          "--temp"
          "1.0"
          "--top-p"
          "0.95"
          "--top-k"
          "20"
          "--min-p"
          "0"
        ];
        # Device 0 is the RX 7900 XT (gfx1100); device 1 is the Ryzen iGPU
        # (gfx1036), which this ROCm build has no kernels for.
        Environment = ["HIP_VISIBLE_DEVICES=0"];
        Restart = "on-failure";
        RestartSec = 5;
        TimeoutStartSec = "15min";
      };
    };
  };
}

{...}: {
  # pi coding agent (https://pi.dev), pointed at the local llama.cpp server
  # defined in local-llm.nix. Start the server first:
  #   systemctl --user start llama-server
  # then run `pi` and choose the model with /model.
  #
  # Alias, port and context size mirror local-llm.nix; keep the two in sync.
  flake.modules.homeManager.pi = {pkgs, ...}: {
    home.packages = [pkgs.pi-coding-agent];

    home.file.".pi/agent/models.json".text = builtins.toJSON {
      "$schema" = "https://pi.dev/schemas/models.schema.json";
      providers.llama-cpp-local = {
        name = "Local llama.cpp";
        baseUrl = "http://127.0.0.1:8080/v1";
        api = "openai-completions";
        apiKey = "none"; # llama-server is unauthenticated; pi just needs a value
        compat = {
          supportsDeveloperRole = false;
          supportsReasoningEffort = false;
          supportsUsageInStreaming = true;
          maxTokensField = "max_tokens";
        };
        models = [
          {
            id = "swift-qwen3.8-flash-next";
            name = "Swift Qwen3.8-Flash-Next (local)";
            reasoning = false;
            input = ["text"];
            contextWindow = 65536;
            maxTokens = 16384;
            cost = {
              input = 0;
              output = 0;
              cacheRead = 0;
              cacheWrite = 0;
            };
          }
        ];
      };
    };
  };
}

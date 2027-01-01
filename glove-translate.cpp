// glove-translate: the translations of Glove Code, with Bergamot (the engine of the translations
// of Firefox), on this computer and offline. It loads a model once and then answers each line
// of the standard input with its translation on one line of the standard output:
//
//   glove-translate <folder of the model: model.bin, lex.bin, vocab.spm>
//
// A line in is one paragraph (a line break inside it is written "\n", a backslash "\\"); the
// answer comes escaped the same way. An empty line is answered with an empty line.
#include <iostream>
#include <string>
#include <vector>

#include "translator/parser.h"
#include "translator/response.h"
#include "translator/response_options.h"
#include "translator/service.h"
#include "translator/translation_model.h"

static std::string unescape(const std::string &s) {
  std::string o;
  for (size_t i = 0; i < s.size(); i++) {
    if (s[i] == '\\' && i + 1 < s.size()) {
      char c = s[++i];
      o += c == 'n' ? '\n' : c;
    } else {
      o += s[i];
    }
  }
  return o;
}

static std::string escape(const std::string &s) {
  std::string o;
  for (char c : s) {
    if (c == '\\') o += "\\\\";
    else if (c == '\n') o += "\\n";
    else if (c != '\r') o += c;
  }
  return o;
}

int main(int argc, char *argv[]) {
  using namespace marian::bergamot;
  if (argc < 2) {
    std::cerr << "usage: glove-translate <folder of the model>\n";
    return 2;
  }
  std::string dir = argv[1];
  std::string config =
      "beam-size: 1\n"
      "normalize: 1.0\n"
      "word-penalty: 0\n"
      "max-length-break: 128\n"
      "mini-batch-words: 1024\n"
      "workspaces: 128\n"
      "max-length-factor: 2.0\n"
      "skip-cost: true\n"
      "cpu-threads: 0\n"
      "quiet: true\n"
      "quiet-translation: true\n"
      "gemm-precision: int8shiftAlphaAll\n"
      "alignment: soft\n"
      "ssplit-mode: paragraph\n"
      "models: [\"" + dir + "/model.bin\"]\n"
      "vocabs: [\"" + dir + "/vocab.spm\", \"" + dir + "/vocab.spm\"]\n"
      "shortlist: [\"" + dir + "/lex.bin\", 50, 50]\n";
  BlockingService::Config sc;
  sc.cacheSize = 2000;
  sc.logger.level = "off";
  BlockingService service(sc);
  auto model = std::make_shared<TranslationModel>(config, MemoryBundle{});
  std::ios::sync_with_stdio(false);
  std::string line;
  std::cout << "ready" << std::endl;
  while (std::getline(std::cin, line)) {
    if (line.empty()) {
      std::cout << std::endl;
      continue;
    }
    std::vector<std::string> in{unescape(line)};
    std::vector<ResponseOptions> opts(1);
    auto out = service.translateMultiple(model, std::move(in), opts);
    std::cout << escape(out.front().target.text) << std::endl;
  }
  return 0;
}

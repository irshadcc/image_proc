#include <iostream>
#include <vector>
#include <string>
#include <filesystem>
#include <regex>

namespace fs = std::filesystem;

std::vector<fs::path> glob_files(const fs::path& directory, const std::string& pattern) {
    std::vector<fs::path> matched_files;
    std::string regex_pattern = pattern;
    // Replace '*' with '.*' for regex and '?' with '.'
    regex_pattern = std::regex_replace(regex_pattern, std::regex("\\*"), ".*");
    regex_pattern = std::regex_replace(regex_pattern, std::regex("\\?"), ".");
    const std::regex file_regex(regex_pattern);

    try {
        for (const auto& entry : fs::directory_iterator(directory)) {
            if (entry.is_regular_file()) {
                if (std::regex_match(entry.path().filename().string(), file_regex)) {
                    matched_files.push_back(entry.path());
                }
            }
        }
    } catch (const fs::filesystem_error& ex) {
        std::cerr << "Filesystem error: " << ex.what() << std::endl;
    }

    return matched_files;
}

int main(int argc, char** argv) {
    // Example: find all files ending with .txt in the current directory
    std::vector<fs::path> files = glob_files(".", ".*\\.txt"); 

    std::cout << "Matched files:" << std::endl;
    for (const auto& file : files) {
        std::cout << file.string() << std::endl;
    }

    return 0;
}

#include <fcntl.h>
#include <pwd.h>
#include <sys/file.h>
#include <sys/types.h>
#include <unistd.h>

#include <cerrno>
#include <climits>
#include <cstdio>
#include <cstdlib>
#include <ctime>
#include <string>

static std::string home_dir() {
    // Prefer the passwd database; fall back to $HOME.
    if (const passwd *pw = getpwuid(getuid())) {
        if (pw->pw_dir && *pw->pw_dir) return pw->pw_dir;
    }
    const char *h = std::getenv("HOME");
    return h ? h : "";
}

static std::string sanitize(std::string s) {
    for (char &c : s)
        if (c == '\n' || c == '\r' || c == '\t') c = ' ';
    return s;
}

int main(int argc, char **argv) {
    if (argc < 2) return 0;

    std::string cmd;
    for (int i = 1; i < argc; ++i) {
        if (i > 1) cmd += ' ';
        cmd += argv[i];
    }
    cmd = sanitize(cmd);
    if (cmd.find_first_not_of(' ') == std::string::npos) return 0;

    const std::string home = home_dir();
    if (home.empty()) return 1;
    const std::string path = home + "/.command_history.txt";

    char ts[32];
    std::time_t now = std::time(nullptr);
    std::tm tmv{};
    localtime_r(&now, &tmv);
    std::strftime(ts, sizeof ts, "%Y-%m-%d %H:%M:%S", &tmv);

    char cwd[PATH_MAX];
    if (!getcwd(cwd, sizeof cwd)) cwd[0] = '\0';

    std::string line = cmd + '\n';

    int fd = open(path.c_str(), O_WRONLY | O_CREAT | O_APPEND | O_CLOEXEC, 0600);
    if (fd < 0) return 1;
    flock(fd, LOCK_EX);  // several terminals may write at once
    ssize_t n = write(fd, line.data(), line.size());
    flock(fd, LOCK_UN);
    close(fd);
    return n == static_cast<ssize_t>(line.size()) ? 0 : 1;
}

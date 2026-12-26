// Route one interleaved two-line FASTA stream to two identical pairs of pipes.
// The consumer reads the two mates of each spot separately. Nothing is retained.
#include <condition_variable>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <memory>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

using Chunk = std::shared_ptr<std::string>;

[[noreturn]] void fail(const char *msg) {
    std::fprintf(stderr, "%s\n", msg);
    std::_Exit(2);
}

struct Channel {
    std::deque<Chunk> buf;
    std::mutex guard;
    std::condition_variable cv;
    void put(Chunk data) {
        std::unique_lock<std::mutex> lock(guard);
        cv.wait(lock, [&]{ return buf.size() < 64; });
        buf.push_back(data);
        cv.notify_all();
    }
    void route(const char *path) {
        FILE *out = std::fopen(path, "wb");
        if (!out) fail("Cannot open a pipe");
        for (;;) {
            std::unique_lock<std::mutex> lock(guard);
            cv.wait(lock, [&]{ return !buf.empty(); });
            Chunk data = buf.front();
            buf.pop_front();
            cv.notify_all();
            lock.unlock();
            if (!data) break;
            if (std::fwrite(data->data(), 1, data->size(), out) != data->size())
                fail("Incomplete write");
        }
        if (std::fclose(out)) fail("Cannot close a pipe");
    }
};

int main(int argc, char **argv) {
    if (argc != 5) fail("Four output paths required");
    Channel channels[4];
    std::vector<std::thread> writers;
    for (int j=0; j<4; ++j)
        writers.emplace_back(&Channel::route, &channels[j], argv[j+1]);
    long long n = 0, bases[2] = {0,0};
    char h1[2048], h2[2048], a[4096], b[4096];
    bool complete = false;
    while (!complete) {
        Chunk x = std::make_shared<std::string>(), y = std::make_shared<std::string>();
        x->reserve(1048576);
        y->reserve(1048576);
        for (int k=0; k<4096; ++k) {
            if (!std::fgets(h1,sizeof(h1),stdin)) { complete=true; break; }
            if (!std::fgets(a,sizeof(a),stdin) || !std::fgets(h2,sizeof(h2),stdin)
                || !std::fgets(b,sizeof(b),stdin))
                fail("Incomplete pair");
            if (h1[0]!='>' || h2[0]!='>' || !std::strchr(a,'\n') || !std::strchr(b,'\n')
                || std::strlen(a)<2 || std::strlen(b)<2 || a[0]=='>' || b[0]=='>')
                fail("Expected two lines per read");
            long long i1=0,i2=0; int r1=0,r2=0;
            if (std::sscanf(h1,">%lld/%d",&i1,&r1)!=2 ||
                std::sscanf(h2,">%lld/%d",&i2,&r2)!=2 || i1!=n+1 || i2!=i1 || r1!=1 || r2!=2)
                fail("Spot or read order differs");
            x->append(h1); x->append(a);
            y->append(h2); y->append(b);
            bases[0]+=std::strlen(a)-1; bases[1]+=std::strlen(b)-1;
            ++n;
        }
        if (!x->empty()) {
            channels[0].put(x); channels[1].put(y); channels[2].put(x); channels[3].put(y);
        }
    }
    if (std::ferror(stdin) || n==0) fail("Missing records");
    for (auto &ch:channels) ch.put(nullptr);
    for (auto &t:writers) t.join();
    std::printf("%lld %lld %lld\n",n,bases[0],bases[1]);
}

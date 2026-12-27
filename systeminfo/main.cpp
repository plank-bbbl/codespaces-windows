// SystemInfo.exe - 输出配置和系统信息
// 构建: g++ -O2 -static -o SystemInfo.exe main.cpp
#include <windows.h>
#include <lmcons.h>
#include <intrin.h>
#include <cstdio>
#include <cstring>
#include <ctime>

typedef LONG(WINAPI* RtlGetVersionPtr)(PRTL_OSVERSIONINFOW);

int main() {
    printf("=== SystemInfo ===\n");

    // OS 版本
    HMODULE ntdll = GetModuleHandleW(L"ntdll.dll");
    if (ntdll) {
        auto RtlGetVersion = (RtlGetVersionPtr)GetProcAddress(ntdll, "RtlGetVersion");
        if (RtlGetVersion) {
            RTL_OSVERSIONINFOW os = {};
            os.dwOSVersionInfoSize = sizeof(os);
            if (RtlGetVersion(&os) == 0) {
                printf("OS: Windows %lu.%lu (Build %lu) %ls\n",
                       os.dwMajorVersion, os.dwMinorVersion, os.dwBuildNumber,
                       os.szCSDVersion);
            }
        }
    }
#ifdef _WIN64
    printf("Arch: x64\n");
#else
    printf("Arch: x86\n");
#endif

    // CPU
    int regs[4] = {};
    char brand[49] = {};
    __cpuid(regs, 0x80000000);
    if ((unsigned)regs[0] >= 0x80000004) {
        __cpuid((int*)(brand + 0), 0x80000002);
        __cpuid((int*)(brand + 16), 0x80000003);
        __cpuid((int*)(brand + 32), 0x80000004);
        printf("CPU: %s\n", brand);
    }
    SYSTEM_INFO si = {};
    GetSystemInfo(&si);
    printf("CPU cores (logical): %lu\n", si.dwNumberOfProcessors);

    // 内存
    MEMORYSTATUSEX mem = {};
    mem.dwLength = sizeof(mem);
    if (GlobalMemoryStatusEx(&mem)) {
        printf("RAM total: %.2f GB\n", mem.ullTotalPhys / 1073741824.0);
        printf("RAM free:  %.2f GB (%lu%% used)\n",
               mem.ullAvailPhys / 1073741824.0, mem.dwMemoryLoad);
    }

    // 磁盘 C:
    ULARGE_INTEGER freeBytes = {}, totalBytes = {};
    if (GetDiskFreeSpaceExW(L"C:\\", &freeBytes, &totalBytes, nullptr)) {
        printf("Disk C: total %.2f GB, free %.2f GB\n",
               totalBytes.QuadPart / 1073741824.0,
               freeBytes.QuadPart / 1073741824.0);
    }

    // 计算机名 / 用户
    wchar_t name[MAX_COMPUTERNAME_LENGTH + 1] = {};
    DWORD size = MAX_COMPUTERNAME_LENGTH + 1;
    if (GetComputerNameW(name, &size)) printf("Computer: %ls\n", name);

    wchar_t user[UNLEN + 1] = {};
    size = UNLEN + 1;
    if (GetUserNameW(user, &size)) printf("User: %ls\n", user);

    // 时间
    time_t now = time(nullptr);
    char buf[64] = {};
    struct tm tmv = {};
    localtime_s(&tmv, &now);
    strftime(buf, sizeof(buf), "%Y-%m-%d %H:%M:%S", &tmv);
    printf("Time: %s\n", buf);
    printf("Uptime: %llu seconds\n", GetTickCount64() / 1000);
    return 0;
}

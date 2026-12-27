// Проигрыватель mp3 через winmm.dll (MCI). Синтаксис C# 5 (Windows PowerShell 5.1)
using System;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;

public static class SoundPlayer
{
    [DllImport("winmm.dll", CharSet = CharSet.Unicode)]
    private static extern int mciSendStringW(string command, StringBuilder result, int length, IntPtr callback);

    private static int Send(string command, StringBuilder result = null)
    {
        return mciSendStringW(command, result, result == null ? 0 : result.Capacity, IntPtr.Zero);
    }

    public static void Play(string path, int volume, int maxSeconds)
    {
        int code = Send("open \"" + path + "\" type mpegvideo alias snd");
        if (code != 0) throw new Exception("Не удалось открыть файл, код MCI " + code);

        Send("setaudio snd volume to " + volume);
        code = Send("play snd");
        if (code != 0) throw new Exception("Не удалось запустить звук, код MCI " + code);

        // ждём окончания, иначе процесс закроется и звук оборвётся
        var status = new StringBuilder(64);
        var timer = Stopwatch.StartNew();
        do
        {
            Thread.Sleep(100);
            Send("status snd mode", status);
        }
        while (status.ToString() == "playing" && timer.Elapsed.TotalSeconds < maxSeconds);

        Send("close snd");
    }
}

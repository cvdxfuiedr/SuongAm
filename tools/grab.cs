using System;using System.Collections.Generic;using System.Drawing;using System.Drawing.Imaging;using System.Runtime.InteropServices;using System.Text;using System.Threading;
namespace HbttGrab{public static class G{
[DllImport("user32.dll",CharSet=CharSet.Unicode,SetLastError=true)]static extern IntPtr OpenDesktop(string n,int f,bool i,uint a);
[DllImport("user32.dll",SetLastError=true)]static extern bool SetThreadDesktop(IntPtr d);
delegate bool EP(IntPtr h,IntPtr l);
[DllImport("user32.dll")]static extern bool EnumDesktopWindows(IntPtr d,EP p,IntPtr l);
[DllImport("user32.dll")]static extern uint GetWindowThreadProcessId(IntPtr h,out uint p);
[DllImport("user32.dll")]static extern bool IsWindowVisible(IntPtr h);
[DllImport("user32.dll")]static extern bool GetWindowRect(IntPtr h,out RECT r);
[DllImport("user32.dll")]static extern bool PrintWindow(IntPtr h,IntPtr dc,uint f);
[DllImport("user32.dll")]static extern bool SetProcessDPIAware();
struct RECT{public int l,t,r,b;}
public static string Shot(string desk,int pid,string file){string res="?";var th=new Thread(()=>{try{SetProcessDPIAware();var d=OpenDesktop(desk,0,false,0x10000000);if(d==IntPtr.Zero){res="nodesk";return;}SetThreadDesktop(d);IntPtr best=IntPtr.Zero;long area=0;RECT br=new RECT();
EnumDesktopWindows(d,(h,l)=>{uint p;GetWindowThreadProcessId(h,out p);RECT r;if(p==pid&&IsWindowVisible(h)&&GetWindowRect(h,out r)){long a=(long)(r.r-r.l)*(r.b-r.t);if(a>area){area=a;best=h;br=r;}}return true;},IntPtr.Zero);
if(best==IntPtr.Zero){res="nowin";return;}int w=br.r-br.l,hh=br.b-br.t;using(var b=new Bitmap(w,hh))using(var g=Graphics.FromImage(b)){var dc=g.GetHdc();bool ok=PrintWindow(best,dc,2);g.ReleaseHdc(dc);b.Save(file,ImageFormat.Jpeg);res=ok+" "+w+"x"+hh;}}catch(Exception e){res=e.ToString();}});th.Start();th.Join(8000);return res;}
}}

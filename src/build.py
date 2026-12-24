from pathlib import Path
import os,sys,subprocess as sp,shutil,zipfile,re,time,hashlib
root=Path(__file__).resolve().parent
os.chdir(root)
tools=Path(os.environ['BLOOD_HOME']).resolve();sdk=root/'work';win=sdk/'pkg/ui/win'
dxc=Path(os.environ.get('DXC', 'C:/Program Files (x86)/Windows Kits/10/bin/10.0.26100.0/x64/dxc.exe'))
assert os.environ.get('BLOOD_CC'), 'Set BLOOD_CC to your clang.exe path first'
def call(args,limit):
    n=limit
    if os.getenv('STORM_DEADLINE'):n=min(limit,float(os.environ['STORM_DEADLINE'])-time.time())
    if n<=0:raise TimeoutError()
    p=sp.Popen(args,cwd=sdk)
    try:rc=p.wait(n)
    except sp.TimeoutExpired:
        sp.run(['taskkill','/T','/F','/PID',str(p.pid)]);raise
    if rc:sys.exit(rc)
assert hashlib.sha256((tools/'source.zip').read_bytes()).hexdigest()=='04d4864dd9cb02a0fb2cec80801bf038d9d6ccc39ef7c6fdd505f6d214bea513', 'Use the matching official SDK source archive'
with zipfile.ZipFile(tools/'source.zip') as z:
    pre='blood-0d07ddcf89721ce27cff19f8a346029fc0f28937/'
    if not (sdk/'ready').exists():
        for f in z.namelist():
            if not f.startswith(pre) or f.endswith('/'):continue
            p=sdk/f[len(pre):];p.parent.mkdir(exist_ok=True,parents=True);p.write_bytes(z.read(f))
        (sdk/'ready').touch()
    code=z.read(pre+'pkg/ui/win/shaders.hlsl').decode();inc=z.read(pre+'pkg/ui/win/shaders_dxil.inc').decode()
    driver=z.read(pre+'pkg/ui/win/d3d12_win.c').decode()
    driver=driver.replace('idx, DXGI_GPU_PREFERENCE_MINIMUM_POWER,','idx, DXGI_GPU_PREFERENCE_HIGH_PERFORMANCE,').replace('if (SUCCEEDED(hr) && s->device) {\n                    COM_RELEASE(adapter);','if (SUCCEEDED(hr) && s->device) {\n                    fprintf(stderr,"STORM D3D12 hardware: %ls\\n",desc.Description);\n                    COM_RELEASE(adapter);')
    driver=driver.replace('DXGI_FORMAT_B8G8R8A8_UNORM_SRGB : DXGI_FORMAT_R8G8B8A8_UNORM_SRGB','DXGI_FORMAT_B8G8R8A8_UNORM : DXGI_FORMAT_R8G8B8A8_UNORM_SRGB')
    assert 'STORM D3D12' in driver and 'B8G8R8A8_UNORM : DXGI' in driver
    (win/'d3d12_win.c').write_bytes(driver.encode())
for f in root.glob('storm*.blood'):shutil.copyfile(f,sdk/'bench/ui'/f.name)
shader=(root/'cosmos.hlsl').read_text(encoding='utf8')
code=code.replace('float4 image_fs(',shader+'\nfloat4 image_fs(').replace('float4 c = image_tex.SampleLevel(image_samp, inp.uv, 0.0);','float4 c = float4(cosmos(inp.uv),1);')
(win/'shaders.hlsl').write_bytes(code.encode());obj=sdk/'fx.bin'
call([dxc,'-T','ps_6_0','-E','image_fs','-O3','-WX','-Qstrip_debug','-Qstrip_reflect','-Fo',obj,win/'shaders.hlsl'],25)
body=obj.read_bytes();assert body[:4]==b'DXBC' and any(body[4:20]);print('DXIL',len(body),flush=True)
hexdata='\n'.join(','.join(map(str,body[i:i+32]))+',' for i in range(0,len(body),32))
inc,num=re.subn(r'(static const uint8_t ui_dxil_image_fs\[\] = \{).*?\};',lambda m:m[1]+'\n'+hexdata+'\n};',inc,flags=re.S);assert num==1
(win/'shaders_dxil.inc').write_bytes(inc.encode())
if 'shader' not in sys.argv:
    call([tools/'bin/blood.exe','build','--release','storm.main','-o',root/'StormII.exe'],270)
    assert body in (root/'StormII.exe').read_bytes(), 'Native cache has not picked up the new shader. Rebuild in a clean workspace.'
print('READY',time.strftime('%H:%M:%S'))

import base64, os, pathlib, secrets, socket, subprocess, tempfile, time, urllib.request, urllib.error, json, shutil
with socket.socket() as a, socket.socket() as t:
 a.bind(('127.0.0.1',0));t.bind(('127.0.0.1',0))
 ap,tp=a.getsockname()[1],t.getsockname()[1]
 assert ap!=tp
password=secrets.token_urlsafe(18)
auth='Basic '+base64.b64encode(('admin:'+password).encode()).decode()
def status(port,path,authorized=False):
 r=urllib.request.Request(f'http://127.0.0.1:{port}{path}',headers={'Authorization':auth} if authorized else {})
 try:
  with urllib.request.urlopen(r,timeout=3) as f:return f.status, f.read()
 except urllib.error.HTTPError as e:return e.code,b''
with tempfile.TemporaryDirectory(prefix='rvl-brew-smoke-') as td:
 data=str(pathlib.Path(td)/'settings')
 cmd=[shutil.which('radio-valley-live') or 'radio-valley-live','--loopback','--data',data,'--admin-port',str(ap),'--viewer-port',str(tp)]
 def launch(first):
  p=subprocess.Popen(cmd+(['--password-stdin'] if first else []),stdin=subprocess.PIPE if first else subprocess.DEVNULL,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
  if first:p.stdin.write((password+'\n').encode());p.stdin.close()
  return p
 def stop(p):
  if p.poll() is None:
   p.terminate()
   try:p.wait(10)
   except subprocess.TimeoutExpired:p.kill();p.wait(5)
 def ready(p):
  for _ in range(50):
   if p.poll() is not None:raise RuntimeError('Host exited: '+str(p.returncode))
   try:
    if status(tp,'/')[0]==200:return
   except OSError:pass
   time.sleep(.2)
  raise RuntimeError('Host failed to bind')
 p=launch(True)
 try:
  ready(p)
  for port,path,a,expected,label in [(ap,'/',False,401,'Admin auth gate'),(ap,'/',True,200,'Admin HTML'),(ap,'/api/settings',True,200,'Admin settings'),(ap,'/api/settings',False,401,'Settings auth gate'),(tp,'/',False,200,'TV HTML'),(tp,'/api/viewer',False,200,'TV data'),(tp,'/api/settings',False,404,'TV settings blocked')]:
   result,_=status(port,path,a);assert result==expected,(label,result);print(label,result,flush=True)
  assert (os.stat(data).st_mode&0o077)==0
  print('Owner-private state verified',flush=True)
 finally:stop(p)
 p=launch(False)
 try:
  ready(p);assert status(ap,'/api/settings',True)[0]==200;print('Restart retained original password and state',flush=True)
 finally:stop(p)
 for port in (ap,tp):
  with socket.socket() as s:
   assert s.connect_ex(('127.0.0.1',port))!=0
 print('Both test listeners closed; scratch state removed on exit.',flush=True)

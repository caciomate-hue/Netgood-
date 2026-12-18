const securityHeaders = {
  "Content-Security-Policy": "default-src 'self'; img-src 'self' https: data:; style-src 'self' 'unsafe-inline'; script-src 'self' 'unsafe-inline' https://cdn.jsdelivr.net; connect-src 'self' https://ykrhgwhpqkjyofigenuy.supabase.co wss://ykrhgwhpqkjyofigenuy.supabase.co; font-src 'self' data:; frame-ancestors 'none'; base-uri 'self'; form-action 'self'",
  "X-Frame-Options": "DENY",
  "X-Content-Type-Options": "nosniff",
  "Referrer-Policy": "strict-origin-when-cross-origin",
  "Permissions-Policy": "camera=(), microphone=(), geolocation=()"
};
function withHeaders(response, extra={}) {
  const h = new Headers(response.headers);
  for (const [k,v] of Object.entries(securityHeaders)) h.set(k,v);
  for (const [k,v] of Object.entries(extra)) h.set(k,v);
  return new Response(response.body,{status:response.status,statusText:response.statusText,headers:h});
}
export default {
 async fetch(request, env) {
  const url=new URL(request.url);
  if(url.pathname==='/admin/app.html' || url.pathname==='/admin/app.js') {
    return withHeaders(new Response('Not found',{status:404}),{'Cache-Control':'no-store'});
  }
  if(url.pathname==='/admin/app') {
    if(request.method!=='GET') return withHeaders(new Response('Method not allowed',{status:405}));
    const token=(request.headers.get('Authorization')||'').replace(/^Bearer\s+/i,'');
    if(!token || !env.SUPABASE_URL || !env.SUPABASE_ANON_KEY || !env.ADMIN_UID)
      return withHeaders(new Response('Unauthorized',{status:401}),{'Cache-Control':'no-store'});
    const auth=await fetch(env.SUPABASE_URL.replace(/\/$/,'')+'/auth/v1/user',{
      headers:{apikey:env.SUPABASE_ANON_KEY,Authorization:'Bearer '+token}
    });
    if(!auth.ok) return withHeaders(new Response('Unauthorized',{status:401}),{'Cache-Control':'no-store'});
    const user=await auth.json();
    if(user.id!==env.ADMIN_UID) return withHeaders(new Response('Forbidden',{status:403}),{'Cache-Control':'no-store'});
    const asset=await env.ASSETS.fetch(new Request(new URL('/admin/app.html',url)));
    return withHeaders(asset,{'Cache-Control':'no-store, private','X-Robots-Tag':'noindex, nofollow, noarchive'});
  }
  if(url.pathname==='/admin' || url.pathname==='/admin/') {
    const asset=await env.ASSETS.fetch(new Request(new URL('/admin/index.html',url)));
    return withHeaders(asset,{'Cache-Control':'no-store','X-Robots-Tag':'noindex, nofollow, noarchive'});
  }
  const response=await env.ASSETS.fetch(request);
  return withHeaders(response);
 }
};
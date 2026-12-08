import worker from "../index.js";

export async function onRequest(context) {
  const pathname = new URL(context.request.url).pathname;
  if (!pathname.startsWith("/api/") && !pathname.startsWith("/media/")) {
    return context.next();
  }
  return worker.fetch(context.request, context.env);
}

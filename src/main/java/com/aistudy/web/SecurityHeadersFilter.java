package com.aistudy.web;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 给所有响应补充基础安全响应头，降低点击劫持与 MIME 嗅探风险。
 *
 * <p>只做响应头增强，不改动请求流程；静态资源与 /uploads/* 同样生效。</p>
 *
 * <p>默认下发的三项头（与《架构与数据库设计说明书》第 5 章保持一致）：</p>
 * <ul>
 *   <li>{@code X-Content-Type-Options: nosniff} —— 禁止浏览器按内容嗅探 MIME，防止上传文件被当成脚本执行；</li>
 *   <li>{@code X-Frame-Options: SAMEORIGIN} —— 只允许同源页面嵌入，阻断外站点点击劫持；
 *       取 SAMEORIGIN 而非 DENY，是因为站内页面需要同源引用；</li>
 *   <li>{@code Referrer-Policy: no-referrer} —— 跨站跳转不携带来源地址，避免暴露内部路径。</li>
 * </ul>
 */
public class SecurityHeadersFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) {
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        if (response instanceof HttpServletResponse) {
            HttpServletResponse resp = (HttpServletResponse) response;
            resp.setHeader("X-Content-Type-Options", "nosniff");
            resp.setHeader("X-Frame-Options", "SAMEORIGIN");
            resp.setHeader("Referrer-Policy", "no-referrer");
        }
        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
    }
}

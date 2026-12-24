-- 演示错题：在演示账号创建后执行，按用户与标题判重，可重复执行。
-- 仅保留三道基础示例，便于首次启动后查看首页、错题本与公式渲染。

INSERT INTO t_question
    (user_id, subject_id, category_id, title, content, q_type, options,
     correct_answer, answer, analysis, source, difficulty, status)
SELECT u.id, s.id, c.id,
       '利用导数求函数单调区间',
       '已知函数 $f(x)=x^3-3x^2+2$，求函数 $f(x)$ 的单调递增区间。',
       'choice',
       '["A. $(-∞,0)∪(2,+∞)$", "B. $(0,2)$", "C. $(-∞,2)$", "D. $(0,+∞)$"]',
       'A', 'B',
       '求导得 $f''(x)=3x^2-6x=3x(x-2)$，令导数大于零即可。',
       '演示数据', 2, 1
FROM t_user u, t_subject s, t_category c
WHERE u.username = 'student'
  AND s.name = '数学'
  AND c.subject_id = s.id AND c.parent_id = 0 AND c.name = '函数与导数'
  AND NOT EXISTS (
      SELECT 1 FROM t_question q
      WHERE q.user_id = u.id AND q.title = '利用导数求函数单调区间' AND q.status = 1
  );

INSERT INTO t_question
    (user_id, subject_id, category_id, title, content, q_type, options,
     correct_answer, answer, analysis, source, difficulty, status)
SELECT u.id, s.id, c.id,
       '牛顿第二定律应用',
       '质量为 $2 kg$ 的物体受到 $6 N$ 的水平合力，其加速度大小为多少？',
       'choice',
       '["A. $2 m/s^2$", "B. $3 m/s^2$", "C. $4 m/s^2$", "D. $12 m/s^2$"]',
       'B', 'C',
       '由 $F=ma$ 得 $a=F/m=6/2=3 m/s^2$。',
       '演示数据', 1, 1
FROM t_user u, t_subject s, t_category c
WHERE u.username = 'student'
  AND s.name = '物理'
  AND c.subject_id = s.id AND c.parent_id = 0 AND c.name = '运动与力'
  AND NOT EXISTS (
      SELECT 1 FROM t_question q
      WHERE q.user_id = u.id AND q.title = '牛顿第二定律应用' AND q.status = 1
  );

INSERT INTO t_question
    (user_id, subject_id, category_id, title, content, q_type, options,
     correct_answer, answer, analysis, source, difficulty, status)
SELECT u.id, s.id, c.id,
       '语法填空：非谓语动词',
       '____ (finish) his homework, Tom went out to play basketball with his friends.',
       'blank', NULL,
       'Having finished', 'Finished',
       '完成作业发生在出去玩之前，且与主语为主动关系，使用现在分词完成式。',
       '演示数据', 2, 1
FROM t_user u, t_subject s, t_category c
WHERE u.username = 'student'
  AND s.name = '英语'
  AND c.subject_id = s.id AND c.parent_id = 0 AND c.name = '语法填空'
  AND NOT EXISTS (
      SELECT 1 FROM t_question q
      WHERE q.user_id = u.id AND q.title = '语法填空：非谓语动词' AND q.status = 1
  );

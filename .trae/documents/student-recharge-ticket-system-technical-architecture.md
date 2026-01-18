## 1. 架构设计

```mermaid
graph TD
    A[User Browser] --> B[Next.js Frontend]
    B --> C[Supabase Client]
    C --> D[Supabase Auth]
    C --> E[Supabase Database]
    
    subgraph "Frontend Layer"
        B
    end
    
    subgraph "Service Layer (Supabase)"
        D
        E
    end
```

## 2. 技术栈描述

- **前端**: Next.js 14 App Router + React 18 + TypeScript
- **UI框架**: Tailwind CSS 3 + Shadcn/UI + Lucide Icons
- **后端服务**: Supabase (PostgreSQL + Auth + Realtime)
- **初始化工具**: create-next-app
- **部署平台**: Vercel

## 3. 路由定义

| 路由 | 用途 |
|------|------|
| `/` | 学员申请首页，展示申请表单 |
| `/result` | 结果查询页，显示申请状态 |
| `/admin/login` | 管理员登录页面 |
| `/admin/dashboard` | 管理后台，工单管理界面 |

## 4. 数据模型

### 4.1 实体关系图

```mermaid
erDiagram
    TICKET {
        bigint id PK
        timestamptz created_at
        text email
        text name
        text course
        text status
        text reject_reason
    }
```

### 4.2 数据库定义

**工单表 (tickets)**
```sql
-- 创建工单表
CREATE TABLE tickets (
    id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    email TEXT NOT NULL,
    name TEXT NOT NULL,
    course TEXT NOT NULL,
    status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
    reject_reason TEXT
);

-- 设置权限
GRANT SELECT ON tickets TO anon;
GRANT INSERT ON tickets TO anon;
GRANT ALL PRIVILEGES ON tickets TO authenticated;

-- 创建索引
CREATE INDEX idx_tickets_created_at ON tickets(created_at DESC);
CREATE INDEX idx_tickets_status ON tickets(status);
CREATE INDEX idx_tickets_email ON tickets(email);
```

## 5. TypeScript 类型定义

```typescript
// 工单状态枚举
export type TicketStatus = 'pending' | 'approved' | 'rejected';

// 工单接口定义
export interface Ticket {
  id: number;
  created_at: string;
  email: string;
  name: string;
  course: string;
  status: TicketStatus;
  reject_reason: string | null;
}

// 创建工单请求
export interface CreateTicketRequest {
  email: string;
  name: string;
  course: string;
}

// 更新工单状态请求
export interface UpdateTicketStatusRequest {
  status: TicketStatus;
  reject_reason?: string;
}
```

## 6. Supabase 客户端配置

**utils/supabase/client.ts**
```typescript
import { createClient } from '@supabase/supabase-js'
import { Database } from './database.types'

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL!
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!

export const supabase = createClient<Database>(supabaseUrl, supabaseAnonKey)
```

## 7. 环境变量配置

```bash
# .env.local
NEXT_PUBLIC_SUPABASE_URL=your_supabase_project_url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_supabase_anon_key
```

## 8. 核心功能实现要点

### 8.1 学员端功能
- **表单提交**: 使用 Supabase `from('tickets').insert()` 创建工单
- **状态查询**: 使用 Supabase `from('tickets').select()` 查询指定ID工单
- **表单验证**: 前端验证邮箱格式、姓名字符限制

### 8.2 管理端功能
- **用户认证**: 使用 Supabase Auth 邮箱密码登录
- **工单列表**: 使用 Supabase `from('tickets').select().order().range()` 分页查询
- **状态更新**: 使用 Supabase `from('tickets').update()` 更新工单状态

### 8.3 权限控制
- **匿名用户**: 允许创建工单和查询指定工单
- **认证用户**: 拥有所有工单的管理权限
- **行级安全**: 通过 Supabase RLS 策略实现权限控制
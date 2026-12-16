import { Alert, Layout } from 'antd'
import { useState } from 'react'
import { Outlet } from 'react-router-dom'
import HeaderBar from './HeaderBar'
import SideMenu from './SideMenu'

const { Sider, Content } = Layout

export default function AppLayout() {
  const [collapsed, setCollapsed] = useState(false)

  return (
    <Layout className="app-layout">
      <Sider collapsible collapsed={collapsed} onCollapse={setCollapsed} width={220}>
        <div className="logo">预制菜管理</div>
        <SideMenu collapsed={collapsed} />
      </Sider>
      <Layout>
        <HeaderBar
          collapsed={collapsed}
          onToggle={() => setCollapsed((v) => !v)}
        />
        <Content className="app-content">
          {import.meta.env.MODE === 'demo' && (
            <Alert
              type="info"
              showIcon
              title="离线演示 · 样例数据"
              description="可浏览各业务模块、筛选数据和查看单据明细。录入和订单流转需启动完整项目。"
              style={{ marginBottom: 16 }}
            />
          )}
          <Outlet />
        </Content>
      </Layout>
    </Layout>
  )
}

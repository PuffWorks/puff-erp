-- Aftersales submenu order and redirect alignment
UPDATE menus
SET redirect = '/aftersales/dashboard'
WHERE id = 36 AND name = 'aftersales';

UPDATE menus
SET sort = CASE name
  WHEN 'aftersalesDashboard' THEN 1
  WHEN 'aftersalesReports' THEN 2
  WHEN 'aftersalesTickets' THEN 3
  WHEN 'warrantySearch' THEN 4
  WHEN 'aftersalesPartRequests' THEN 5
  WHEN 'aftersalesRMAOrders' THEN 6
  WHEN 'aftersalesVisits' THEN 7
  ELSE sort END
WHERE parent_id = 36;

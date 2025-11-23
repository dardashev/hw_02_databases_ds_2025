

file_2 = open('D:\mipt\data_bases\hw2\orders_new.csv', 'w')

with open('D:\mipt\data_bases\hw2\orders.csv') as f:

    first_line = True

    for line in f:
        
        if first_line:
            # пропускаем заголовок
            first_line = False
            continue
        
        if line.startswith('\"'):
            line = line.replace('""""', 'False').replace('"', '')
        elif line.find('""""') != -1:
            line = line.replace('""""', 'False')
        else:
            file_2.write(line)

file_2.close()
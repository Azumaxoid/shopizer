#!/bin/bash
source ~/scripts/option.sh
if [ -f /tmp/back.pid ]; then
  kill $(cat /tmp/back.pid);
  echo "起動中のAPIサービスを停止しました。"
fi
echo "APIサービスを起動します。しばらくお待ちください。"
cd ~/shopizer/sm-shop
./mvnw spring-boot:run -Dspring-boot.run.profiles=local > /tmp/back.log &
echo $! > /tmp/back.pid
for _ in `seq 0 1000`; do
  if [[ 1 -eq `grep "Started ShopApplication" /tmp/back.log | wc -l` ]]; then
    echo "";
    echo "APIサービスのプロセスが起動しました。HTTPレスポンスを確認中..."
    break;
  fi;
  echo -e ". \c";
  sleep 2.83;
done;

# Javaアプリの初回リクエスト遅延をウォームアップして解消する
for _ in `seq 0 60`; do
  STATUS=$(curl -s -o /dev/null -w "%{http_code}" --max-time 10 http://localhost:8080/api/v1/cart/ 2>/dev/null)
  if [[ "$STATUS" -ge 200 && "$STATUS" -lt 600 ]]; then
    echo "APIサービスがHTTPリクエストを受け付けています (HTTP $STATUS)。"
    if [[ -n "$_SANDBOX_ID" ]]; then
      echo "APIサービスが起動しました。 http://$HOSTNAME.$_SANDBOX_ID.instruqt.io:3000 にアクセスしてみましょう。"
    else
      echo "APIサービスが起動しました。 "
    fi
    break;
  fi;
  echo -e "w \c";
  sleep 3;
done;

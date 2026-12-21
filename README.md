<p align="center">
  <img src="assets/icon/app_icon.png" width="88" alt="">
</p>
<h1 align="center">Shop Pro</h1>
<p align="center">
  Product catalog &amp; stock management<br>
  ပစ္စည်းစာရင်းနဲ့ လက်ကျန်အရေအတွက် စီမံရန်
</p>
<p align="center">
  <a href="#english">English</a> ·
  <a href="#myanmar">မြန်မာဘာသာ</a> ·
  <a href="#setup">Setup / စတင်ရန်</a>
</p>

## English

Shop Pro is a Flutter app for managing a sample product catalog. Search by name or product code (SKU). Use **Sort** to arrange products by name, price, or stock.

> **How long do changes last?** **Refresh** keeps your changes. Closing the app completely and reopening it restores the original [DummyJSON](https://dummyjson.com/docs/products) catalog. Use sample data only.

### Try it with a desk lamp

Open **Products → New product** and enter these values. Each SKU must be unique. You can leave **Category** and **Description** blank.

| Name | SKU | Price (USD) | Stock |
| --- | --- | ---: | ---: |
| Desk lamp | `LAMP-01` | 19.50 | 6 |

1. **Add** — Select **Save**. The lamp appears at the top of the list with a **Local only** label.
2. **Find** — Search for `LAMP-01` to bring up the lamp.
3. **Edit** — Select the pencil icon, change **Stock** from 6 to 5, and select **Save**.
4. **Delete** — Select the trash icon, check the product name, and confirm.

On small screens, open the menu beside the product to find **Edit** and **Delete**. If the catalog fails to load, check your internet connection and select **Retry**.

<a name="myanmar"></a>

## မြန်မာဘာသာ

Shop Pro မှာ နမူနာပစ္စည်းစာရင်းကို ကြည့်ပြီး ဈေးနှုန်းနဲ့ လက်ကျန်အရေအတွက်ကို ပြင်နိုင်ပါတယ်။ ပစ္စည်းအမည် ဒါမှမဟုတ် ပစ္စည်းကုဒ် (SKU) နဲ့ ရှာနိုင်ပါတယ်။ အမည်၊ ဈေးနှုန်း ဒါမှမဟုတ် လက်ကျန်အရေအတွက်အလိုက် စီချင်ရင် **Sort** ကို နှိပ်ပါ။

> **ပြင်ထားတာတွေ ဘယ်အချိန်ထိ ရှိနေမလဲ။** **Refresh** နှိပ်ရင် ပြင်ထားတာတွေ ဆက်ရှိနေပါမယ်။ App ကို လုံးဝပိတ်ပြီး ပြန်ဖွင့်ရင် [DummyJSON](https://dummyjson.com/docs/products) ရဲ့ မူလစာရင်းကို ပြန်ရပါမယ်။ နမူနာအချက်အလက်တွေပဲ သုံးပါ။

### စားပွဲတင်မီးအိမ်တစ်လုံး ထည့်ကြည့်မယ်

**Products → New product** ကို နှိပ်ပြီး အောက်ကအတိုင်း ဖြည့်ပါ။ SKU က တခြားပစ္စည်းတွေရဲ့ ကုဒ်နဲ့ မတူရပါဘူး။ **Category** နဲ့ **Description** ကို မဖြည့်ဘဲ ထားနိုင်ပါတယ်။

| အမည် | ကုဒ် (SKU) | ဈေးနှုန်း (USD) | လက်ကျန် |
| --- | --- | ---: | ---: |
| Desk lamp | `LAMP-01` | 19.50 | 6 |

1. **ထည့်ရန်** — **Save** ကို နှိပ်ပါ။ စာရင်းရဲ့ အပေါ်ဆုံးမှာ မီးအိမ်ကို **Local only** အမှတ်အသားနဲ့ တွေ့ရပါမယ်။
2. **ရှာရန်** — ရှာဖွေရေးအကွက်မှာ `LAMP-01` လို့ ရိုက်ထည့်ပါ။
3. **ပြင်ရန်** — ခဲတံပုံကို နှိပ်ပြီး **Stock** မှာ 6 ကနေ 5 လို့ ပြောင်းပါ။ ပြီးရင် **Save** ကို နှိပ်ပါ။
4. **ဖျက်ရန်** — အမှိုက်ပုံးပုံကို နှိပ်ပြီး ပစ္စည်းအမည်ကို စစ်ပါ။ မှန်ရင် အတည်ပြုပါ။

မျက်နှာပြင်သေးရင် ပစ္စည်းဘေးက မီနူးမှာ **Edit** နဲ့ **Delete** ကို ရွေးနိုင်ပါတယ်။ စာရင်းမပေါ်လာရင် အင်တာနက်ချိတ်ဆက်မှုကို စစ်ပြီး **Retry** ကို နှိပ်ပါ။

<a name="setup"></a>

## Run locally · ကိုယ့်စက်မှာ စတင်သုံးနည်း

Use Flutter with Dart `^3.14.3` as specified in [pubspec.yaml](pubspec.yaml). Connect a device or start an emulator. Run these commands from the project folder.

Dart `^3.14.3` နဲ့ ကိုက်ညီတဲ့ Flutter ကို သုံးပါ။ ဖုန်းချိတ်ပါ ဒါမှမဟုတ် emulator ဖွင့်ပါ။ Project ဖိုင်တွဲထဲမှာ Terminal ဖွင့်ပြီး အောက်က command တွေကို တစ်ကြောင်းချင်း ရိုက်ထည့်ပါ။

```sh
flutter doctor
flutter pub get
flutter run
```

The catalog needs internet access. No account or API key is required.

စာရင်းရယူဖို့ အင်တာနက် လိုပါတယ်။ အကောင့်နဲ့ API key မလိုပါဘူး။

<details>
<summary><strong>How the API works · API အလုပ်လုပ်ပုံ</strong></summary>

[ProductBloc](lib/features/products/presentation/bloc/product_bloc.dart) manages the catalog, loading progress, and errors. [ProductApi](lib/features/products/data/datasources/product_remote_datasource.dart) sends requests through Dio. Open **API requests** (↕) to see response codes and timings.

ProductBloc က ပစ္စည်းစာရင်း၊ စာရင်းရယူနေတဲ့ အခြေအနေနဲ့ အမှားတွေကို စီမံပေးပါတယ်။ ProductApi က Dio နဲ့ request တွေ ပို့ပါတယ်။ တုံ့ပြန်မှုကုဒ်နဲ့ ကြာချိန်ကို **API requests** (↕) မှာ ကြည့်နိုင်ပါတယ်။

| Action | လုပ်ဆောင်ချက် | Request |
| --- | --- | --- |
| Load or refresh | စာရင်းရယူရန် | `GET /products?limit=0` |
| Add | အသစ်ထည့်ရန် | `POST /products/add` |
| Edit an original product | မူလပစ္စည်းကို ပြင်ရန် | `PUT /products/{id}` |
| Delete an original product | မူလပစ္စည်းကို ဖျက်ရန် | `DELETE /products/{id}` |

DummyJSON simulates changes. After the initial POST, [DummyJsonSession](lib/features/products/data/repositories/dummy_json_session.dart) handles edits and deletions of **Local only** products inside the app. To see PUT and DELETE requests, try an item from the original catalog.

DummyJSON က ပြောင်းလဲမှုတွေကို server မှာ မသိမ်းပါဘူး။ အသစ်ထည့်ပြီးတဲ့ **Local only** ပစ္စည်းတွေကို ပြင်တာ၊ ဖျက်တာတွေက App ထဲမှာပဲ ဖြစ်ပါတယ်။ PUT နဲ့ DELETE request တွေကို ကြည့်ချင်ရင် မူလစာရင်းထဲက ပစ္စည်းတစ်ခုကို ရွေးပြီး စမ်းကြည့်ပါ။

</details>

<details>
<summary><strong>Checks and tests · စစ်ဆေးနည်း</strong></summary>

**Code checks and offline tests · ကုဒ်စစ်ဆေးရန်နဲ့ အင်တာနက်မလိုဘဲ စမ်းသပ်ရန်**

```sh
flutter analyze lib test tool
flutter test
```

**Product actions and error recovery · ပစ္စည်းစာရင်း ပြင်ဆင်ပုံနဲ့ အမှားတွေကို ဖြေရှင်းပုံ စစ်ရန်**

```sh
flutter test test/catalog_crud_test.dart
```

**Live API test · အင်တာနက်ကနေ DummyJSON နဲ့ တိုက်ရိုက်စမ်းသပ်ရန်**

```sh
flutter test tool/dummyjson_contract_test.dart --reporter expanded
```

</details>

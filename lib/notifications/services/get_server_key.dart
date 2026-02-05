import 'package:googleapis_auth/auth_io.dart';

class GetServerKey {
  Future<String> getServerKeyToken() async {
    final scopes = [
      'https://www.googleapis.com/auth/userinfo.email',
      'https://www.googleapis.com/auth/firebase.database',
      'https://www.googleapis.com/auth/firebase.messaging',
    ];

    final client = await clientViaServiceAccount(
      ServiceAccountCredentials.fromJson({
        "type": "service_account",
        "project_id": "digital-business-card-fb59b",
        "private_key_id": "dd1a168c50e55df9c92e76af18bd15ed680095d8",
        "private_key":
            "-----BEGIN PRIVATE KEY-----\nMIIEvwIBADANBgkqhkiG9w0BAQEFAASCBKkwggSlAgEAAoIBAQDK9vV4P9S/S6vB\ngQ2B7lhqvnwPPtUecNxjMCZyKuejlAnQ/L0tWQgPgmWdJ3SkHrDBCmprER/vSblW\n6z+PBRMiAf1Cxpaub+LCDLSLhxe+SUfHjP9GRjzrAOF7p6E4v0XXmOkaBuCxaEZ0\nR8sNfmUneZYw0azfEgB2AfPS9rjH0arxGABgBUKMIiQA5xa5qPz+Pf+3+wjeDzaK\nID73HbxY+pcmgSfzHgzH/T7p+kJwBi+6ZPbj08JekF9yiakqtLxMC8xTmWxP+j+i\ni1uzDnsrDCevoBA4wKHe3z05akzesquCjZK62trmL8uChY9jx93Tu7PeK6r1W10x\nNvaHu1QVAgMBAAECggEARt53dL75Brih5uWsdT9noRIVGG+sk739viaMbhXcHwps\naQwu9Bwfy+aQm5Cw0jOjLSx5XxwyJef8rsRiw4oWlavTJlNYPt1zdKViD0wi9r74\nsM1jP0L8N2Rt1zL/gOSMuwy56+wV3exWmXiOBo6pPGDgl/hGn/dVsN7ap8GdYKuN\nvtJvBuiP7wNItOsN2A2+PJ6f/DLbPQu2bApFx6mKJuoczOh+gTo4yKQqi119/Jjg\nT4B54rEZZmiRbR79+XDhLFE9DyHd9nFc+e+XPQXS8GQoeK0H3gHE+cTOWzQdZoaY\nKIHgalPzNBlolR3G7uDHB0/5sZUiq+eEHvwgPEVnewKBgQD8Sd8Kg02Xow0242bw\nGflq8RZmKaSDkjo72gfZtaiCCx/BcUf0j1AgXDVbM7K6ySQayxFrzRf/cxMwyhgi\nOMswerZoJbq4jwVvWkOUVzPl5+Y0FXFMVXUwEObiSYG5UBNfYyLbZ4jA92v7tbri\neTMNsrcz28Vn4udQ9nBkb3Hl2wKBgQDN81T5foEZRTdc/sLYbipHT9kfA7WOSUD9\ntg5Lq+kpaBGfB91mfuLFQxl4Jz8QGwSYUrhzxHVFPQJ+xEW0yOykymvBdtmMqC3H\nevfoECIdIf/x51h+GjGhaS1DYfHMiunuFqJ06qOQvqXeDsIMtbEiWmhIhrvLtI1i\n4oYB6TzozwKBgQCXEnUpCm9QOicTkyB07ljYnP1Yt973mnycknbY+1qoZJjjcT4x\nSBAnEJAyyMZh60hfcvI/p1STdwkq0hmZhIDHyvOncdBZ6+rJPzfwgDdnmHHVBnIN\nz66Y1cYsAvBXU4gGOosI7vqI8qAK3kvGieT0cuwZdaTEDK+PX8L1oXaGuQKBgQDG\nLdkfHDRudMSJoD0utxPH+3Ya+h7DBIqdmYq4Fn0Pcy1BsvfBoWfmGmNv05RDkzwg\nt7j27Z1LOyIjigrppE7TZFW8nPlK+KrUwee8T4oELqtzxALLlbkccXE03hMnmKTy\njqVVjFRI/KvvupPQVyZUwFqJL92Wb+99sCzzudT60QKBgQC3vJIbE+oa0V2hPMbO\nA4oFCXL8494cYjcax8CTQGSTL3lEI9u972fvL7xaP09x9rE3t2RAU5hYNEMUy12f\nUx26u18DtdBjk4m7jz69td/tbgiOfZzCtvq2lnUUGRATcPtjSaiclyhg7hEWsMJs\n290eehysyOrbh/BgLvAL3oSbxA==\n-----END PRIVATE KEY-----\n",
        "client_email":
            "firebase-adminsdk-fbsvc@digital-business-card-fb59b.iam.gserviceaccount.com",
        "client_id": "103963714400540895881",
        "auth_uri": "https://accounts.google.com/o/oauth2/auth",
        "token_uri": "https://oauth2.googleapis.com/token",
        "auth_provider_x509_cert_url":
            "https://www.googleapis.com/oauth2/v1/certs",
        "client_x509_cert_url":
            "https://www.googleapis.com/robot/v1/metadata/x509/firebase-adminsdk-fbsvc%40digital-business-card-fb59b.iam.gserviceaccount.com",
        "universe_domain": "googleapis.com",
      }),
      scopes,
    );
    final accessServerKey = client.credentials.accessToken.data;
    return accessServerKey;
  }
}

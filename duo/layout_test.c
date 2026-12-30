// SPDX-License-Identifier: GPL-3.0-or-later
// cc -std=c11 duo/layout_test.c -lm -o .work/layout_test && .work/layout_test
#include "DuoLayout.h"
#include <assert.h>
#include <stdio.h>

int main(void) {
    assert(duo_fold_state(false, true, 145));
    assert(duo_fold_state(true, true, 151));
    assert(!duo_fold_state(false, true, 151));
    assert(!duo_fold_state(true, true, 160));
    assert(!duo_fold_state(true, false, 90));
    const int sizes[][2] = {{669,951},{951,669},{466,678},{678,466}};
    const double ratios[] = {16./9,4./3,21./9,1,9./16};
    int tests = 0;
    for (int s=0;s<4;s++) for (int f=0;f<2;f++) for (int r=0;r<5;r++) {
        double w=sizes[s][0], h=sizes[s][1];
        DuoLayout l=duo_layout(w,h,ratios[r],s<2,f, s==2?62:0,84,24);
        DuoBox p=l.picture, c=l.controls;
        assert(p.x>=0 && p.y>=0 && p.width>0 && p.height>0);
        assert(p.x+p.width<=w+1e-6 && p.y+p.height<=h+1e-6);
        assert(fabs(p.width/p.height-ratios[r])<1e-6);
        assert(c.width==w && c.height>0 && c.y+c.height==h);
        if (w<h) assert(p.y+p.height<=c.y+1e-6);
        if (s==0 && f) assert(p.y+p.height<=floor(h/2)-12+1e-6 && c.y>=floor(h/2)+12);
        if (s==2) assert(p.y>=62);
        if (s==3) assert(p.x>=84 && p.x+p.width<=w-84);
        if (w>h) assert(c.y==0 && p.y+p.height<=h-24+1e-6);
        tests++;
    }
    printf("%d layouts and fold transitions passed\n",tests);
}
